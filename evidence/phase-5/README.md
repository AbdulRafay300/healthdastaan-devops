# Phase 2 observability evidence

These files document the local, isolated monitoring profile in the dedicated `kind-hd-devops` cluster. They contain no credentials or application log payloads.

- [verification.md](verification.md) records actual component health, scrape results, dashboards, logs and the synthetic alert test.
- [grafana-dashboard.png](grafana-dashboard.png) shows request rate, P95/P99 latency, 5xx ratio, node CPU/memory, pod CPU/memory and availability. The separate [dashboard JSON](../../monitoring/prometheus/dashboard.json) includes the 5xx count and Loki panels.
- [application-metrics.png](application-metrics.png) shows the private application metrics endpoint. [prometheus-targets.png](prometheus-targets.png) shows both backend replicas up; [prometheus-scrape-pools.png](prometheus-scrape-pools.png) shows node exporter and kube-state-metrics targets.
- [grafana-loki-log-metadata.png](grafana-loki-log-metadata.png) shows a real searchable Loki query with pod metadata substituted for log bodies. The verification report records five streams and 20 returned entries without exposing their payloads.
- [prometheus-alert-rule.png](prometheus-alert-rule.png) shows the installed rule healthy and inactive under normal traffic. [promtool-synthetic-alert-result.png](promtool-synthetic-alert-result.png) shows the retained Job's successful synthetic pending, firing and resolved assertions.

Capture date: 2026-12-19. Grafana, Loki and Prometheus are ClusterIP-only and are not exposed outside the local Kind cluster.
