# HealthDastaan Phase 2 implementation and evidence

Use this register with the four-page Phase 2 MVP submission guide. A checked item needs a commit, run URL, reproducible test result or screenshot. Keep credentials and sensitive logs out of all evidence. A successful image build alone cannot prove live deployment.

## 2.1 Repository and review

- [x] Dedicated DevOps repository with imported application sources in src at commit 6aa0767.
- [ ] Confirm the Phase 1 product and identify the MVP journey to demonstrate using only synthetic records.
- [ ] Review the published tree and history for credentials, including the admin sanitizer test. The flagged web archive was omitted. Remove or rotate any real exposed secret before publication. A public release needs permission for all included source and assets.
- [x] Make the dedicated repository public. Verify its public URL while signed out. Check that src, docker, k8s, .github/workflows and monitoring contain tracked deliverables. Empty local directories are absent from GitHub.
- [x] Protect main with one independent approval for the latest push, stale approval dismissal, administrator enforcement, 14 required PR checks, and no force pushes or deletions. PR #3 merged into development; independently approved PR #4 promoted it to protected main.
- [ ] Use GitHub repository secrets for sensitive pipeline values. Keep real values out of Docker build arguments, source, committed manifests and screenshots. Set only non-sensitive deployment variables in GitHub Variables.

Commits 004f630 and 6aa0767 went directly to main during bootstrap. Preserve the history, record the exception honestly and ask the instructor how it will be evaluated. Protection affects future changes.

## 2.2 Docker and local testing

The [Docker guide](../docker/README.md) covers Windows setup, local endpoints, independent secrets, synthetic accounts, and verification. The earlier database-only foundation smoke test remains available under `docker/compose.db.yaml` and `scripts/Test-Phase2Database.ps1`.

```powershell
.\scripts\Initialize-DevOpsSecrets.ps1
docker compose up --build -d --wait
.\scripts\Verify-DevOps.ps1 -Recreate
```

- [x] Build the complete local stack with the root Compose file, service readiness checks, non-root application runtime users, and dedicated networks and persistent volumes.
- [x] Apply the checked-in Prisma migrations and seed synthetic records in isolated PostgreSQL 16. Verify pgvector and fail-closed, forced RLS through the restricted `NOBYPASSRLS` API role.
- [x] Verify the patient PHR and document journey, web staff sign-in, admin MFA challenge, Flutter web assets, and private MinIO and AI integration.
- [x] Verify browser routing and exact-origin CORS, and use private DNS for server-to-server calls. Remove production API and FHIR fallback destinations from the local runtime.
- [x] Prepare versioned local images and document the future GHCR commit-tag naming convention.
- [x] Publish and deploy immutable GHCR images in the delivery phase. The main workflow published all 11 SHA and `latest` tag pairs and automatically deployed the reviewed v1.0.0 and v1.0.1 releases. [Release evidence](../evidence/phase-4/verification.md)

See the [Task 2.2 verification record](../evidence/phase-2-task-2.2.md) for executed commands, results, and the limits of the demo.

## 2.3 Kubernetes

- [x] Use Kind locally and verify AWS evaluation capacity, eligibility, credits and estimated operating cost before the existing K3s deployment. The single evaluation node is an ongoing AWS cost and must be shut down when no longer needed; see [AWS cost controls](aws-k3s.md).
- [x] Verify the checked-in Deployments, image names, replicas, resource limits and probes in Kind, with ClusterIP for private services, PVCs for state and Traefik routing.
- [x] Verify the Kind ConfigMap and runtime Secret resource names. The application uses separate service credentials and private database and metrics listeners. [Configuration and probe evidence](../evidence/task-2.3/screenshots/compose-config-and-probes.png)
- [x] Verify the Kind rolling update, migration Job isolation, rollback, and request continuity from outside the cluster. Public K3s rollout verification is tracked under live delivery.

Task 2.3 local implementation and verification are recorded in the [Kubernetes evidence report](../evidence/phase-2-task-2.3.md). The isolated three-node Kind cluster has all application replicas ready, private stateful services with bound PVCs, completed migration and storage setup Jobs, and Traefik ingress on loopback port 8088. Existing verification exercised local APIs, frontend/authentication flows, storage persistence, pod recovery and an upgrade/rollback probe. The existing AWS K3s evaluation deployment serves the reviewed v1.0.1 release over HTTPS. The HTTP redirect was corrected to standard port 443 and verified with GET and POST. The successful automatic deployment passed its SSM Helm and rollout checks; see the [release record](../evidence/phase-4/verification.md). Known Task 2.3 limitations remain: AI inference returns HTTP 501, admin MFA is incompletely verified, and seven moderate dependency advisories were recorded.

## 2.4 and 2.5 Delivery and live evaluation

- [x] Review and merge the implementation branch before enabling `.github/workflows/cicd.yml`. PR run 50408997523 passed all 14 required jobs; independently approved PR #4 merged into protected main. The main run published all 11 image tag pairs. PR #5 merged the corrected immutable OIDC trust template; the owner applied it to the live role, and later main runs passed OIDC and SSM. See the [release record](../evidence/phase-4/verification.md).
- [x] Automatically update live Kubernetes workloads and wait for rollout success. The fixed SSM release path used Helm rollback-on-failure and `kubectl rollout status`; main run 50427287054 passed. No manual restart or deployment was used for the v1.0.1 change. The initial v1.0.0 rollout recorded two 502 samples and remains documented.
- [x] Deploy the initial `App Version: v1.0.0` footer through the reviewed pipeline and capture the [public BEFORE screenshot](../evidence/phase-4/live-v1.0.0-before.png). The independently approved [version PR #6](https://github.com/AbdulRafay300/healthdastaan-devops/pull/6) and protected-main [promotion PR #7](https://github.com/AbdulRafay300/healthdastaan-devops/pull/7) delivered exactly `App Version: v1.0.1 - Live Change Verified`. The [public AFTER screenshot](../evidence/phase-4/live-v1.0.1-after.png) and [44/44 rollout samples](../evidence/phase-4/v1.0.1-rollout-uptime.csv) are retained.

## 2.6 Observability

- [x] The backend defines a private `/metrics` listener with request totals, duration histograms and bounded route labels. Targeted unit tests pass; only Prometheus in the monitoring namespace is allowed to scrape port 9464.
- [x] Grafana Alloy, Loki, Prometheus, Node Exporter and kube-state-metrics are installed in the dedicated local Kind profile. The backend has two healthy scrape targets; all configured targets are healthy; node and pod metrics are present; Grafana and Loki access is private.
- [x] The dashboard includes request rate, P95/P99, 5xx count/ratio, node/pod CPU and memory, availability/restarts and searchable Loki logs. The exported [dashboard JSON](../monitoring/prometheus/dashboard.json) and existing readable captures are indexed in [Task 2.6 evidence](../evidence/phase-5/README.md). A `promtool` test using synthetic metric series verified the automated rule's traffic guard, pending period, firing threshold and resolution. The live local rule remains inactive under healthy traffic; external Alertmanager delivery and runtime fault injection were not required or exercised. The university brief allows Alloy only if the instructor accepts it in place of Promtail; that acceptance remains a grading dependency.

## Submission evidence

1. Public repository URL with the complete application, Dockerfiles, manifests and workflow.
2. Public live application HTTP or HTTPS URL verified outside the development network.
3. Public Grafana dashboard or exported dashboard JSON plus screenshots of live metrics and Loki streams.
4. High-resolution diagram showing GitHub, CI/CD, registry, Kubernetes, public entry and observability data flows.
5. One unedited 3-5 minute video showing the working MVP, reviewed version change, automated delivery, live updated URL and monitoring changes. Rehearse with actual pipeline timings.
6. Root README with setup, API documentation, architecture and individual team contributions.

See the [rubric tracker](phase-2-rubric-tracker.md), [monitoring guide](monitoring.md), [CI/CD guide](ci-cd.md), [architecture details](architecture-details.md), [live-update evidence](live-update.md), [submission checklist](submission-checklist.md), and [screenshot index](../evidence/README.md). The project owner handles the demo video and architecture diagram.

Marking weights are 25 for containerization and orchestration, 25 for CI/CD and live verification, 25 for observability, 15 for MVP functionality and 10 for documentation and video.
