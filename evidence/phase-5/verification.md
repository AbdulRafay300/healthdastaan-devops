# Local observability verification

**Date:** 2026-12-19 01:37 +05:00
**Context:** `kind-hd-devops`
**Application namespace:** `hd-devops`
**Monitoring namespace:** `monitoring`

## Results

- **PASS — Isolation:** all cluster operations used `kind-hd-devops`. No AWS API was called. No original FYP service was used, no Compose service was stopped, and no existing database volume was deleted or reset. Monitoring Services are `ClusterIP`; Grafana access requires authentication and a local port-forward.
- **PASS — Application:** backend Deployment is 2/2; web, admin, AI and mobile web are each 2/2. PostgreSQL, MinIO and FHIR StatefulSets are each 1/1. Local web, API readiness, admin login and mobile routes returned HTTP 200 through the loopback Traefik ingress.
- **PASS — Backend health and RLS:** `/v1/health/ready` returned HTTP 200 with status `ready`, DB `ok`, HAPI `ok`, `rls.enforced=true`, role `healthdastaan_app`, `isSuperuser=false` and `bypassRls=false`.
- **PASS — Metrics runtime:** image `hd-devops-backend:obs-20261219-r2` is 105,869,381 bytes (about 101 MiB) and runs as `node` (UID 1000). Its private listener is port 9464. Prometheus scraped both backend replicas, 2/2 `up`; that port is not exposed by Ingress or the API HTTP listener and a dedicated NetworkPolicy allows only the Prometheus workload in `monitoring`.
- **PASS — Monitoring health:** Prometheus, Grafana, Prometheus Operator, kube-state-metrics, Alloy and Loki workloads are Ready. Node Exporter is Ready on all three Kind nodes. All configured Prometheus targets were `up` after disabling four Kind control-plane targets whose metrics endpoints are not exposed. The API served the `HealthDastaanBackendHigh5xxRate` rule as `inactive` under normal traffic; the measured 5xx ratio was zero.
- **PASS — Dashboard and log pipeline:** Grafana authenticated using the ignored local credential file and served the `HealthDastaan DevOps` dashboard with Prometheus and Loki datasources. Dashboard PromQL returned request rate, P95/P99, node CPU/memory, pod CPU/memory and availability series. The 5xx panels render zero for no-error/low-traffic windows. A Loki range query returned five `hd-devops` log streams and 20 sample entries; contents were not printed or captured.
- **PASS — Synthetic alert lifecycle:** the non-root `hd-devops-prometheus-rule-tests-v2` Job ran `promtool test rules` against synthetic counters. Output: `SUCCESS`. Cases asserted normal traffic below the minimum, no firing before the two-minute `for` period, firing above 5%, and resolution after the synthetic error rate fell. No failure was injected into the application. Alertmanager notifications remain disabled.
- **PASS — Persistence footprint:** application PVCs for PostgreSQL (5 GiB), MinIO (2 GiB) and FHIR (2 GiB) remain Bound. Monitoring has Bound 2 GiB Prometheus and 2 GiB Loki PVCs.
- **PASS — Host usage snapshot:** Kind node container memory was approximately 2.27 GiB (worker), 1.75 GiB (worker 2), and 1.29 GiB (control plane) at capture time. The Kubernetes Metrics API (`kubectl top`) is still unavailable; dashboard node/pod metrics are supplied by Prometheus and exporters.

## Commands represented by this evidence

```powershell
kubectl config current-context
kubectl -n hd-devops get deploy,statefulset,pods,svc,pvc
kubectl -n monitoring get deploy,statefulset,pods,svc,pvc
kubectl -n monitoring get servicemonitor,prometheusrule
```

The metrics verification used the Prometheus Targets page and API. Grafana screenshots mask the application log panel. No secrets, tokens, local `.env.secrets` files, log payloads, patient records or AWS credentials are present here.

## Limits

This is local Kind evidence, not an AWS monitoring deployment. A real alert delivery channel and a runtime firing/resolution in the live Prometheus process were not tested; the rule's lifecycle was exercised by the isolated `promtool` test job. Alloy's substitution for Promtail still needs instructor acceptance. Existing product limits remain AI inference HTTP 501, incomplete admin MFA verification, and seven moderate dependency advisories.
