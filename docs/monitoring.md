# Local observability

This guide describes the isolated Kind monitoring profile. It is not installed on the AWS evaluation cluster. All monitoring Services are `ClusterIP`; use a local `kubectl port-forward` to view Grafana. No Ingress, NodePort, public credential, or remote monitoring service is configured.

## Components and retention

- Prometheus, Grafana, Prometheus Operator, kube-state-metrics and Node Exporter from the pinned `kube-prometheus-stack` chart `96.8.0`. Kind-only scrapes for kube-controller-manager, etcd, kube-proxy and scheduler are disabled because Kind does not expose those metrics ports.
- Loki `22.5.0` in single-binary mode with filesystem storage and a 2 GiB PVC; retention is 24 hours.
- Grafana Alloy chart `1.17.0`, one replica, Kubernetes API log discovery for the `hd-devops` application labels, and bounded CPU/memory resources. Promtail is not used.
- Prometheus uses a 2 GiB PVC, 12-hour retention and a 1 GiB retention-size limit. Grafana data is ephemeral and the login password is generated independently in ignored `.env.secrets/monitoring_grafana_admin`.
- Prometheus can scrape only the backend's separate port 9464 through a dedicated NetworkPolicy. That port is absent from public Ingress and the API's HTTP listener. Metric labels use normalized route templates, a bounded HTTP-method set, status code, and fixed service name; URLs, query strings, patient identifiers, and request bodies are not metric labels.

The chart sources and versions are explicit in [the install script](../scripts/Deploy-Observability.ps1) and values under `monitoring/`. See the [kube-prometheus-stack release](https://github.com/prometheus-community/helm-charts/releases), [Loki Helm installation guide](https://grafana.com/docs/loki/latest/setup/install/helm/install-monolithic/), and [Alloy chart source](https://github.com/grafana/alloy/tree/main/operations/helm/charts/alloy) when deliberately refreshing pinned dependencies.

## Install into the dedicated local cluster

The backend image must contain the metrics endpoint code. Build and load only that changed image, then update the Helm release. This does not touch AWS or Docker Compose data:

```powershell
docker build --file src/backend/Dockerfile --target backend --tag hd-devops-backend:obs-1.0.0 src/backend
kind load docker-image hd-devops-backend:obs-1.0.0 --name hd-devops
helm upgrade healthdastaan charts/healthdastaan --namespace hd-devops --reuse-values --set-string images.backend.tag=obs-1.0.0 --set-string ingress.controllerNamespace=traefik --wait --timeout 10m
kubectl rollout status deployment/hd-devops-backend -n hd-devops --timeout=5m
.\scripts\Deploy-Observability.ps1
```

The install script refuses any kubectl context except `kind-hd-devops`, generates a local Grafana password without displaying it, installs pinned Prometheus Operator CRDs if missing, and applies monitoring resources only to the `monitoring` namespace plus the narrowly scoped metrics NetworkPolicy in `hd-devops`. The Prometheus rule fixture Job is isolated, non-root, has no service-account token, and tests synthetic counter series without sending errors to the application.

Verify collection:

```powershell
kubectl -n monitoring get pods,services,pvc
kubectl -n monitoring get servicemonitor,prometheusrule
kubectl -n monitoring port-forward service/hd-monitoring-grafana 4300:80
```

Open `http://127.0.0.1:4300` in a local browser. Retrieve the generated password only in a private terminal session if needed; do not print it into CI logs or screenshots. The account is `admin`. Stop the port-forward with Ctrl+C when finished. No host port is published by a Kubernetes Service.

The bundled `HealthDastaan DevOps` dashboard includes request rate, P95/P99 latency, 5xx ratio and count, node and pod CPU/memory, ready pods and restarts, and Loki application logs. A PrometheusRule fires when the 5xx ratio exceeds 5% for two minutes and traffic exceeds three requests per minute. Alertmanager notifications are disabled. The isolated `promtool test rules` Job passed normal/no-alert, pending-before-two-minutes, firing, and resolved synthetic-counter cases; the running application's alert is currently inactive, as expected for healthy traffic. This validates the expression and state transitions without introducing a fault into the application.

## Reading and troubleshooting the signals

Prometheus collects the backend metrics endpoint through the dedicated ServiceMonitor; inspect target health before interpreting dashboard gaps. In Grafana, request rate shows traffic volume, P95/P99 panels show tail latency, and the 5xx panels show server-error behavior. The 5xx alert is meaningful only when the ratio is above 5% for two minutes and traffic is above three requests per minute.

Loki receives application pod logs through Alloy's Kubernetes API discovery. In Grafana Explore, select Loki and start with `{namespace="hd-devops"}` before adding workload labels or a text filter. If logs are absent, check Alloy readiness and recent Alloy logs, then confirm the application labels. If metrics are absent, check the ServiceMonitor, Prometheus targets and backend metrics NetworkPolicy. Keep these checks inside `kind-hd-devops`; AWS K3s does not install this monitoring profile.

## Evidence state

On 2026-12-19, the dedicated Kind install was executed. Both backend metrics targets were `up`, all configured Prometheus targets were healthy after disabling unavailable Kind control-plane scrapes, Grafana authenticated and served the dashboard, Loki returned recent `hd-devops` log streams without exposing their contents, and both monitoring PVCs were Bound. See the sanitized [verification record](../evidence/phase-5/verification.md), the [dashboard screenshot](../evidence/phase-5/grafana-dashboard.png), [backend target screenshot](../evidence/phase-5/prometheus-targets.png), and [alert rule screenshot](../evidence/phase-5/prometheus-alert-rule.png). Alloy is selected because Promtail is EOL; confirm the course rubric accepts Alloy before treating this collector substitution as a grading PASS.
