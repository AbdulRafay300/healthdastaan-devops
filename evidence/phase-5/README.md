# Phase 2 observability evidence

These files document the local, isolated monitoring profile in the dedicated `kind-hd-devops` cluster. They contain no credentials or application log payloads.

- [verification.md](verification.md) records actual component health, scrape results, dashboards, logs and the synthetic alert test.
- [grafana-dashboard.png](grafana-dashboard.png) shows the authenticated dashboard with the log panel hidden to avoid displaying log content.
- [prometheus-targets.png](prometheus-targets.png) shows both backend metrics replicas up.
- [prometheus-alert-rule.png](prometheus-alert-rule.png) shows the production rule inactive during healthy traffic; its synthetic state-transition test is recorded in the verification report.

Capture date: 2026-12-19. Grafana, Loki and Prometheus are ClusterIP-only and are not exposed outside the local Kind cluster.
