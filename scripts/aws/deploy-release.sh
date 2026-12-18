#!/usr/bin/env bash
set -euo pipefail
umask 077

if [[ "$(id -u)" -ne 0 ]]; then
  echo 'Run only through the reviewed SSM deployment document.' >&2
  exit 2
fi
if [[ $# -ne 2 ]]; then
  echo 'Usage: deploy-release.sh sha-<40-lowercase-hex> <semver>' >&2
  exit 2
fi
readonly IMAGE_TAG="$1"
readonly APP_VERSION="$2"
[[ "$IMAGE_TAG" =~ ^sha-[0-9a-f]{40}$ ]] || { echo 'Invalid immutable image tag.' >&2; exit 2; }
[[ "$APP_VERSION" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || { echo 'Invalid application version.' >&2; exit 2; }

readonly ROOT=/opt/hd-devops
export KUBECONFIG=/etc/rancher/k3s/k3s.yaml
for tool in kubectl helm; do command -v "$tool" >/dev/null || { echo "Missing required tool: $tool" >&2; exit 3; }; done
kubectl get namespace hd-devops >/dev/null
helm status healthdastaan --namespace hd-devops >/dev/null

# Keep the existing PostgreSQL image values until a separate data compatibility check.
helm upgrade healthdastaan "$ROOT/charts/healthdastaan" \
  --namespace hd-devops --reuse-values --rollback-on-failure --wait=watcher --wait-for-jobs --timeout 12m \
  --set-string "appVersion=${APP_VERSION}" \
  --set-string "images.backend.tag=${IMAGE_TAG}" \
  --set-string "images.ai.tag=${IMAGE_TAG}" \
  --set-string "images.web.tag=${IMAGE_TAG}" \
  --set-string "images.admin.tag=${IMAGE_TAG}" \
  --set-string "images.mobile.tag=${IMAGE_TAG}" \
  --set-string "images.migrate.tag=${IMAGE_TAG}" \
  --set-string "images.minio.tag=${IMAGE_TAG}" \
  --set-string "images.minioInit.tag=${IMAGE_TAG}" \
  --set-string "images.fhir.tag=${IMAGE_TAG}"

for workload in backend ai web admin mobile; do
  kubectl rollout status "deployment/hd-devops-${workload}" -n hd-devops --timeout=300s
done
for workload in postgres minio fhir; do
  kubectl rollout status "statefulset/hd-devops-${workload}" -n hd-devops --timeout=300s
done
printf 'PASS immutable image tag deployed with Helm rollback enabled; appVersion=%s\n' "$APP_VERSION"
