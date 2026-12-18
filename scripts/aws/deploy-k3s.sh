#!/usr/bin/env bash
set -euo pipefail
umask 077

if [[ "$(id -u)" -ne 0 ]]; then
  echo 'Run this script through the SSM-forwarded SSH session with sudo.' >&2
  exit 2
fi
for tool in kubectl helm curl openssl base64 jq dig; do command -v "$tool" >/dev/null || { echo "BLOCKED: missing $tool." >&2; exit 3; }; done

export KUBECONFIG=/etc/rancher/k3s/k3s.yaml
if [[ ! -r "$KUBECONFIG" ]]; then
  echo 'BLOCKED: readable K3s kubeconfig is required for both kubectl and Helm.' >&2
  exit 12
fi

readonly ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd)"
readonly CHART="${ROOT}/charts/healthdastaan"
readonly VALUES="${CHART}/values-k3s.yaml"
readonly SECRET_DIR="/root/.config/hd-devops-secrets"
readonly CERT_MANAGER_VERSION="v1.21.3"
readonly CERT_MANAGER_CHART="oci://quay.io/jetstack/charts/cert-manager"

: "${HD_DEVOPS_DOMAIN:?Set the user-owned apex domain (for example, demo.example.org).}"
: "${HD_DEVOPS_CONTACT_EMAIL:?Set the certificate contact email.}"
: "${HD_DEVOPS_IMAGE_TAG:?Set sha- followed by the full 40-character source commit SHA.}"
[[ "$HD_DEVOPS_IMAGE_TAG" =~ ^sha-[0-9a-f]{40}$ ]] || { echo 'BLOCKED: image tag must be sha- plus a full lowercase 40-character commit SHA.' >&2; exit 4; }
[[ "$HD_DEVOPS_DOMAIN" =~ ^[A-Za-z0-9.-]+\.[A-Za-z]{2,}$ && "$HD_DEVOPS_DOMAIN" != *CHANGE_ME* ]] || { echo 'BLOCKED: invalid or placeholder domain.' >&2; exit 5; }
[[ "$HD_DEVOPS_CONTACT_EMAIL" =~ ^[^[:space:]@]+@[^[:space:]@]+\.[^[:space:]@]+$ ]] || { echo 'BLOCKED: invalid certificate contact email.' >&2; exit 6; }

readonly ADMIN_DOMAIN="admin.${HD_DEVOPS_DOMAIN}"
readonly MOBILE_DOMAIN="mobile.${HD_DEVOPS_DOMAIN}"
IMDS_TOKEN="$(curl --fail --silent --show-error --max-time 3 -X PUT -H 'X-aws-ec2-metadata-token-ttl-seconds: 60' http://169.254.169.254/latest/api/token)"
PUBLIC_IP="$(curl --fail --silent --show-error --max-time 3 -H "X-aws-ec2-metadata-token: ${IMDS_TOKEN}" http://169.254.169.254/latest/meta-data/public-ipv4)"
unset IMDS_TOKEN
dns_records() {
  local host="$1" record_type="$2" response status
  if ! response="$(dig +time=3 +tries=1 +noall +comments +answer "$host" "$record_type" 2>/dev/null)"; then
    return 1
  fi
  status="$(sed -n 's/.*status: \([^, ]*\),.*/\1/p' <<<"$response")"
  [[ "$status" == 'NOERROR' ]] || return 1
  awk -v type="$record_type" '$3 == "IN" && $4 == type { print $5 }' <<<"$response"
}

for host in "$HD_DEVOPS_DOMAIN" "$ADMIN_DOMAIN" "$MOBILE_DOMAIN"; do
  if ! a_records="$(dns_records "$host" A)"; then
    echo "BLOCKED: DNS A lookup failed for $host; refusing certificate issuance." >&2
    exit 7
  fi
  if ! grep -Fxq "$PUBLIC_IP" <<<"$a_records"; then
    echo "BLOCKED: $host must resolve to this node's public IPv4 before certificate issuance." >&2
    exit 7
  fi
  if ! aaaa_records="$(dns_records "$host" AAAA)"; then
    echo "BLOCKED: DNS AAAA lookup could not be verified for $host; refusing certificate issuance." >&2
    exit 8
  fi
  if [[ -n "$aaaa_records" ]]; then
    echo "BLOCKED: remove the AAAA record for $host or verify that IPv6 routes to this node." >&2
    exit 8
  fi
done

if ! kubectl wait --for=condition=Ready nodes --all --timeout=10s >/dev/null; then
  echo 'BLOCKED: K3s node is not Ready.' >&2
  exit 9
fi
mkdir -p -m 0700 "$SECRET_DIR"
kubectl apply -f "${ROOT}/k8s/namespace.yaml" >/dev/null
generate_secret() {
  local name="$1" prefix="${2:-}"
  if [[ ! -s "${SECRET_DIR}/${name}" ]]; then
    { printf '%s' "$prefix"; openssl rand -hex 16; } >"${SECRET_DIR}/${name}"
    chmod 0600 "${SECRET_DIR}/${name}"
  fi
}
for name in pg_owner pg_migrate pg_app jwt_access jwt_refresh cnic_hmac cnic_key minio_root_password s3_password payment_webhook; do generate_secret "$name"; done
generate_secret minio_root_user hd-root-
generate_secret s3_user hd-app-
for name in demo_admin demo_patient demo_patient_two demo_staff; do generate_secret "$name" 'Aa1!'; done

read -r -p 'GHCR username (package read access only): ' GHCR_USERNAME
[[ "$GHCR_USERNAME" =~ ^[A-Za-z0-9-]+$ ]] || { echo 'BLOCKED: invalid GHCR username.' >&2; exit 10; }
unset GHCR_TOKEN GHCR_AUTH
read -r -s -p 'GHCR read:packages token (input hidden): ' GHCR_TOKEN; echo
[[ -n "$GHCR_TOKEN" ]] || { echo 'BLOCKED: empty GHCR token.' >&2; exit 11; }
DOCKER_CONFIG_FILE="$(mktemp "${SECRET_DIR}/docker-config.XXXXXX")"
chmod 0600 "$DOCKER_CONFIG_FILE"
GHCR_AUTH="$(printf '%s' "${GHCR_USERNAME}:${GHCR_TOKEN}" | base64 -w0)"
jq -n --arg username "$GHCR_USERNAME" --arg password "$GHCR_TOKEN" --arg auth "$GHCR_AUTH" \
  '{auths:{"ghcr.io":{username:$username,password:$password,auth:$auth}}}' >"$DOCKER_CONFIG_FILE"
trap 'rm -f -- "$DOCKER_CONFIG_FILE"' EXIT
unset GHCR_TOKEN GHCR_AUTH GHCR_USERNAME
kubectl create secret generic hd-devops-ghcr --namespace hd-devops --from-file=.dockerconfigjson="$DOCKER_CONFIG_FILE" --type=kubernetes.io/dockerconfigjson --dry-run=client -o yaml | kubectl apply -f - >/dev/null
rm -f -- "$DOCKER_CONFIG_FILE"
trap - EXIT

create_secret() {
  local name="$1"; shift
  kubectl create secret generic "$name" --namespace hd-devops "$@" --dry-run=client -o yaml | kubectl apply -f - >/dev/null
}
create_secret hd-devops-db-bootstrap --from-file="pg_owner=${SECRET_DIR}/pg_owner" --from-file="pg_app=${SECRET_DIR}/pg_app" --from-file="pg_migrate=${SECRET_DIR}/pg_migrate"
create_secret hd-devops-db-migration --from-file="pg_migrate=${SECRET_DIR}/pg_migrate" --from-file="demo_admin=${SECRET_DIR}/demo_admin" --from-file="demo_patient=${SECRET_DIR}/demo_patient" --from-file="demo_patient_two=${SECRET_DIR}/demo_patient_two" --from-file="demo_staff=${SECRET_DIR}/demo_staff"
create_secret hd-devops-backend-runtime --from-file="pg_app=${SECRET_DIR}/pg_app" --from-file="jwt_access=${SECRET_DIR}/jwt_access" --from-file="jwt_refresh=${SECRET_DIR}/jwt_refresh" --from-file="cnic_hmac=${SECRET_DIR}/cnic_hmac" --from-file="cnic_key=${SECRET_DIR}/cnic_key" --from-file="s3_user=${SECRET_DIR}/s3_user" --from-file="s3_password=${SECRET_DIR}/s3_password" --from-file="payment_webhook=${SECRET_DIR}/payment_webhook"
create_secret hd-devops-minio-root --from-file="minio_root_user=${SECRET_DIR}/minio_root_user" --from-file="minio_root_password=${SECRET_DIR}/minio_root_password"
create_secret hd-devops-minio-app --from-file="s3_user=${SECRET_DIR}/s3_user" --from-file="s3_password=${SECRET_DIR}/s3_password"

helm upgrade --install cert-manager "$CERT_MANAGER_CHART" --version "$CERT_MANAGER_VERSION" --namespace cert-manager --create-namespace --set crds.enabled=true --wait --timeout 8m >/dev/null
kubectl rollout status deployment/cert-manager -n cert-manager --timeout=180s >/dev/null
kubectl rollout status deployment/cert-manager-webhook -n cert-manager --timeout=180s >/dev/null
cat <<ISSUER | kubectl apply -f - >/dev/null
apiVersion: cert-manager.io/v1
kind: ClusterIssuer
metadata:
  name: letsencrypt-prod
spec:
  acme:
    email: ${HD_DEVOPS_CONTACT_EMAIL}
    server: https://acme-v02.api.letsencrypt.org/directory
    privateKeySecretRef:
      name: hd-devops-letsencrypt-account
    solvers:
      - http01:
          ingress:
            class: traefik
            podTemplate:
              spec:
                securityContext:
                  runAsNonRoot: true
                  seccompProfile:
                    type: RuntimeDefault
                resources:
                  requests: { cpu: 10m, memory: 16Mi }
                  limits: { cpu: 100m, memory: 64Mi }
ISSUER

helm upgrade --install healthdastaan "$CHART" --namespace hd-devops --values "$VALUES" \
  --set-string "ingress.host=${HD_DEVOPS_DOMAIN}" \
  --set-string "ingress.adminHost=${ADMIN_DOMAIN}" \
  --set-string "ingress.mobileHost=${MOBILE_DOMAIN}" \
  --set-string "images.backend.tag=${HD_DEVOPS_IMAGE_TAG}" \
  --set-string "images.ai.tag=${HD_DEVOPS_IMAGE_TAG}" \
  --set-string "images.web.tag=${HD_DEVOPS_IMAGE_TAG}" \
  --set-string "images.admin.tag=${HD_DEVOPS_IMAGE_TAG}" \
  --set-string "images.mobile.tag=${HD_DEVOPS_IMAGE_TAG}" \
  --set-string "images.postgres.tag=${HD_DEVOPS_IMAGE_TAG}" \
  --set-string "images.migrate.tag=${HD_DEVOPS_IMAGE_TAG}" \
  --set-string "images.minio.tag=${HD_DEVOPS_IMAGE_TAG}" \
  --set-string "images.minioInit.tag=${HD_DEVOPS_IMAGE_TAG}" \
  --set-string "images.fhir.tag=${HD_DEVOPS_IMAGE_TAG}" \
  --wait --wait-for-jobs --timeout 25m >/dev/null

for deployment in backend ai web admin mobile; do kubectl rollout status "deployment/hd-devops-${deployment}" -n hd-devops --timeout=240s >/dev/null; done
kubectl wait --for=condition=Ready certificate/hd-devops-public -n hd-devops --timeout=10m >/dev/null
kubectl wait --for=jsonpath='{.type}'=kubernetes.io/tls secret/hd-devops-public-tls -n hd-devops --timeout=10m >/dev/null

cat >/tmp/hd-devops-traefik-redirect.yaml <<'REDIRECT'
apiVersion: helm.cattle.io/v1
kind: HelmChartConfig
metadata:
  name: traefik
  namespace: kube-system
spec:
  valuesContent: |-
    additionalArguments:
      - --entryPoints.web.http.redirections.entryPoint.to=:443
      - --entryPoints.web.http.redirections.entryPoint.scheme=https
REDIRECT
kubectl apply -f /tmp/hd-devops-traefik-redirect.yaml >/dev/null
kubectl rollout status deployment/traefik -n kube-system --timeout=180s >/dev/null
rm -f /tmp/hd-devops-traefik-redirect.yaml
echo 'PASS Helm deployment finished; generated synthetic credentials remain root-only on the node. Do not print them into terminal logs or screenshots.'
