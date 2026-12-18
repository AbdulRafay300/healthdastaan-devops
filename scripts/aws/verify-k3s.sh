#!/usr/bin/env bash
set -euo pipefail
umask 077

if [[ "$(id -u)" -ne 0 ]]; then
  echo 'Run through the SSM-forwarded node session with sudo.' >&2
  exit 2
fi
for tool in kubectl curl jq; do command -v "$tool" >/dev/null || { echo "BLOCKED: missing $tool." >&2; exit 3; }; done
: "${HD_DEVOPS_DOMAIN:?Set the deployed apex domain.}"
: "${HD_DEVOPS_EXPECTED_APP_VERSION:=}"

readonly ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd)"
readonly OUT="${ROOT}/evidence/task-2.3/aws"
readonly STAMP="$(date -u +%Y%m%dT%H%M%SZ)"
readonly REPORT="${OUT}/verification-${STAMP}.txt"
mkdir -p -m 0700 "$OUT"
exec > >(tee "$REPORT") 2>&1
chmod 0600 "$REPORT"

echo "AWS K3s verification (UTC): ${STAMP}"
echo 'Secrets and credential values are deliberately excluded.'
kubectl wait --for=condition=Ready nodes --all --timeout=60s >/dev/null
for workload in backend ai web admin mobile; do
  kubectl rollout status "deployment/hd-devops-${workload}" -n hd-devops --timeout=300s >/dev/null
done
for workload in postgres minio fhir; do
  kubectl rollout status "statefulset/hd-devops-${workload}" -n hd-devops --timeout=300s >/dev/null
done
deployment_json="$(kubectl get deployments -n hd-devops -o json)"
printf '%s\n' "$deployment_json" | jq -e '(.items | length) == 5 and all(.items[]; .spec.replicas >= 2 and (.status.readyReplicas // 0) == .spec.replicas and (.status.availableReplicas // 0) == .spec.replicas)' >/dev/null
for component in migration storage-init; do
  job_json="$(kubectl get jobs -n hd-devops -l "app.kubernetes.io/component=${component}" -o json)"
  printf '%s\n' "$job_json" | jq -e '(.items | length) >= 1 and any(.items[]; (.status.succeeded // 0) > 0)' >/dev/null
done
pvc_json="$(kubectl get pvc -n hd-devops -o json)"
printf '%s\n' "$pvc_json" | jq -e '[.items[]] | length >= 3 and all(.[]; .status.phase == "Bound")' >/dev/null
echo 'PASS all 5 Deployments have their desired replicas; 3 StatefulSets, initialization Jobs and PVCs are ready.'
printf '\n[NODES]\n'
kubectl get nodes -o wide
printf '\n[DEPLOYMENTS]\n'
kubectl get deployments -n hd-devops -o custom-columns='NAME:.metadata.name,READY:.status.readyReplicas,DESIRED:.spec.replicas,AVAILABLE:.status.availableReplicas'
printf '\n[PODS]\n'
kubectl get pods -n hd-devops -o wide
printf '\n[SERVICES AND ENDPOINTS]\n'
kubectl get services,endpoints -n hd-devops
printf '\n[PERSISTENT CLAIMS]\n'
kubectl get pvc -n hd-devops -o custom-columns='NAME:.metadata.name,STATUS:.status.phase,VOLUME:.spec.volumeName,CAPACITY:.status.capacity.storage,STORAGECLASS:.spec.storageClassName'
printf '\n[INGRESS AND CERTIFICATES]\n'
kubectl get ingress,certificates -n hd-devops -o wide
printf '\n[NETWORK POLICIES]\n'
kubectl get networkpolicies -n hd-devops
printf '\n[NON-ROOT AND PRIVILEGE SUMMARY]\n'
security_summary="$(kubectl get pods -n hd-devops -o json | jq -er '
  [.items[] as $p |
    (($p.spec.initContainers // []) + ($p.spec.containers // []))[] | {pod: $p.metadata.name, container: .name,
      nonRoot: ((.securityContext.runAsNonRoot // $p.spec.securityContext.runAsNonRoot // false) == true),
      privileged: ((.securityContext.privileged // false) == true),
      privilegeEscalation: ((.securityContext.allowPrivilegeEscalation // true) == true),
      tokenAutomount: (($p.spec.automountServiceAccountToken // true) == true)}] |
  .[] | "pod=\(.pod) container=\(.container) runAsNonRoot=\(.nonRoot) privileged=\(.privileged) privilegeEscalation=\(.privilegeEscalation) tokenAutomount=\(.tokenAutomount)"')"
printf '%s\n' "$security_summary"
if grep -Eq 'runAsNonRoot=false|privileged=true|privilegeEscalation=true|tokenAutomount=true' <<<"$security_summary"; then
  echo 'FAIL at least one running application container violates the expected runtime security context.'
  exit 6
fi

echo
echo '[PUBLIC HTTP CHECKS]'
for host in "$HD_DEVOPS_DOMAIN" "admin.${HD_DEVOPS_DOMAIN}" "mobile.${HD_DEVOPS_DOMAIN}"; do
  status="$(curl --silent --show-error --output /dev/null --write-out '%{http_code}' --max-time 15 "https://${host}/")"
  printf '%s https://%s/\n' "$status" "$host"
  [[ "$status" =~ ^(200|301|302|401|403)$ ]] || { echo "FAIL unexpected public response for $host"; exit 4; }
  for method in GET POST; do
    request_path='/'
    [[ "$method" == GET ]] || request_path='/v1/health/ready'
    redirect_response="$(curl --silent --show-error --request "$method" --dump-header - --output /dev/null --write-out $'\n%{http_code}' --max-time 15 "http://${host}${request_path}")"
    redirect_headers="${redirect_response%$'\n'*}"
    redirect_status="${redirect_response##*$'\n'}"
    redirect_location="$(printf '%s\n' "$redirect_headers" | awk 'tolower($1) == "location:" { sub("\r$", "", $2); print $2; exit }')"
    if [[ "$method" == POST ]]; then
      [[ "$redirect_status" =~ ^(307|308)$ ]] || { echo "FAIL POST redirect must preserve the method (307/308) for $host; got $redirect_status"; exit 7; }
    else
      [[ "$redirect_status" =~ ^(301|307|308)$ ]] || { echo "FAIL unexpected GET redirect status for $host: $redirect_status"; exit 7; }
    fi
    case "$redirect_location" in
      "https://${host}/"*|"https://${host}:443/"*) ;;
      *) echo "FAIL redirect location must use public HTTPS port 443 for $host."; exit 8 ;;
    esac
    printf '%s %s http://%s%s -> %s\n' "$method" "$redirect_status" "$host" "$request_path" "$redirect_location"
  done
done
readiness_json="$(curl --fail --silent --show-error --max-time 15 "https://${HD_DEVOPS_DOMAIN}/v1/health/ready")"
printf '%s\n' "$readiness_json" | jq -e '.status == "ready" and .db == "ok" and .hapi == "ok" and .rls.enforced == true and .rls.bypassRls == false' >/dev/null || { echo 'FAIL API readiness, dependencies, or RLS Boolean checks.'; exit 5; }
api_summary="$(printf '%s\n' "$readiness_json" | jq -er '"status=\(.status) version=\(.version) db=\(.db) hapi=\(.hapi) rlsEnforced=\(.rls.enforced) bypassRls=\(.rls.bypassRls)"')"
printf '200 https://%s/v1/health/ready %s\n' "$HD_DEVOPS_DOMAIN" "$api_summary"
if [[ -n "$HD_DEVOPS_EXPECTED_APP_VERSION" ]]; then
  actual_version="$(printf '%s\n' "$readiness_json" | jq -er '.version')"
  [[ "$actual_version" == "$HD_DEVOPS_EXPECTED_APP_VERSION" ]] || { echo "FAIL expected application version $HD_DEVOPS_EXPECTED_APP_VERSION; got $actual_version"; exit 9; }
  echo "PASS application version $actual_version"
fi

echo
echo "PASS sanitized operational snapshot: ${REPORT}"
echo 'Persistence configuration and bound PVCs are recorded above. Pod recreation/data sentinel checks require the separately approved recovery exercise.'
