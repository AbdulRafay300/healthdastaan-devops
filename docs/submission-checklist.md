# Phase 2 submission checklist

Use this checklist with the [university requirement register](phase-2.md), [rubric tracker](phase-2-rubric-tracker.md) and [screenshot index](../evidence/README.md). A checked item has an existing file, executed result or public link; it does not imply a predicted grade.

## Repository and live release

- [x] [Public DevOps repository](https://github.com/AbdulRafay300/healthdastaan-devops) with `src`, `docker`, `k8s`, `.github/workflows`, `monitoring`, charts, scripts and evidence.
- [x] Reviewed promotion into protected `main`; [PR #7](https://github.com/AbdulRafay300/healthdastaan-devops/pull/7) introduced the live version change and [PR #10](https://github.com/AbdulRafay300/healthdastaan-devops/pull/10) promoted final evidence.
- [x] [Successful automatic v1.0.1 pipeline](https://github.com/AbdulRafay300/healthdastaan-devops/actions/runs/50427287054), private GHCR commit tags, fixed SSM deployment, [BEFORE](../evidence/phase-4/live-v1.0.0-before.png), [AFTER](../evidence/phase-4/live-v1.0.1-after.png), and [44/44 rollout probe](../evidence/phase-4/v1.0.1-rollout-uptime.csv).
- [x] Public [web](https://13-229-235-189.sslip.io/), [admin](https://admin.13-229-235-189.sslip.io/login), [mobile web](https://mobile.13-229-235-189.sslip.io/) and [API readiness](https://13-229-235-189.sslip.io/v1/health/ready) URLs, previously verified over HTTPS.
- [x] [Docker evidence](../evidence/phase-2-task-2.2.md), [Kind and K3s evidence](../evidence/phase-2-task-2.3.md), and [live release record](../evidence/phase-4/verification.md).

## Task 2.6 observability

- [x] Backend `/metrics` on private port `9464` and [two healthy Prometheus application targets](../evidence/phase-5/prometheus-targets.png).
- [x] [Node exporter and kube-state-metrics targets](../evidence/phase-5/prometheus-scrape-pools.png), plus Grafana node/pod CPU and memory series.
- [x] [Grafana request rate, P95/P99, 5xx and resource panels](../evidence/phase-5/grafana-dashboard.png) and [exported dashboard JSON](../monitoring/prometheus/dashboard.json).
- [x] [Searchable Loki application pod streams](../evidence/phase-5/grafana-loki-log-metadata.png); screenshot masks log bodies and uses pod metadata.
- [x] Installed [5xx alert rule](../evidence/phase-5/prometheus-alert-rule.png) and [successful synthetic pending/firing/resolved test](../evidence/phase-5/promtool-synthetic-alert-result.png).
- [ ] Instructor confirmation that Alloy is accepted instead of Promtail. The brief makes that substitution conditional. No Promtail replacement or repeat monitoring deployment was performed.

## Submission documents and owner actions

- [x] Root [README](../README.md), [API catalogue](../src/backend/docs/03-api/API_CATALOGUE.md), [OpenAPI JSON](../src/backend/docs/03-api/openapi.json), [Docker](../docker/README.md), [Kubernetes](kubernetes.md), [CI/CD](ci-cd.md), [monitoring](monitoring.md), [AWS](aws-k3s.md), [live update](live-update.md) and [architecture details](architecture-details.md).
- [x] [Evidence index](../evidence/README.md) and [rubric tracker](phase-2-rubric-tracker.md) identify both successful checks and material limits.
- [x] High-resolution architecture diagrams: [end-to-end DevOps architecture](architecture/HealthDastaan_DevOps_Architecture.png) ([PDF](architecture/HealthDastaan_DevOps_Architecture.pdf), [SVG](architecture/HealthDastaan_DevOps_Architecture.svg)) and [high-level delivery design](architecture/HealthDastaan_High_Level.png) ([PDF](architecture/HealthDastaan_High_Level.pdf)), based on [architecture-details.md](architecture-details.md).
- [ ] Owner records the required unedited 3–5 minute demonstration video. No recording or script was prepared in this task.
- [ ] Owner performs any remaining MVP demonstration or testing they want to show, including the patient dashboard, and seeks course guidance on the documented admin MFA and AI HTTP 501 limits. No MVP testing was performed in this task.

The local observability stack is private Kind evidence. Do not present Grafana or Loki as publicly hosted on AWS. The initial baseline rollout's two 502 responses and one external `000` before the successful v1.0.1 rollout window remain disclosed in the [release record](../evidence/phase-4/verification.md).
