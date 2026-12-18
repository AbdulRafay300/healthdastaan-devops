# HealthDastaan Phase 2 implementation and evidence

Use this register with the four-page Phase 2 MVP submission guide. A checked item needs a commit, run URL, reproducible test result or screenshot. Keep credentials and sensitive logs out of all evidence. A successful image build alone cannot prove live deployment.

## 2.1 Repository and review

- [x] Dedicated DevOps repository with imported application sources in src at commit 6aa0767.
- [ ] Confirm the Phase 1 product and identify the MVP journey to demonstrate using only synthetic records.
- [ ] Review the published tree and history for credentials, including the admin sanitizer test. The flagged web archive was omitted. Remove or rotate any real exposed secret before publication. A public release needs permission for all included source and assets.
- [ ] Make the dedicated repository public. Verify its public URL while signed out. Check that src, docker, k8s, .github/workflows and monitoring contain tracked deliverables. Empty local directories are absent from GitHub.
- [ ] Protect main with mandatory PRs, at least one independent approving review, stale approval dismissal and no administrator bypass. Disable force pushes and deletion. Require CI checks after their first run. Every teammate uses a feature branch.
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
- [ ] Publish and deploy an immutable GHCR image in the delivery phase.

See the [Task 2.2 verification record](../evidence/phase-2-task-2.2.md) for executed commands, results, and the limits of the demo.

## 2.3 Kubernetes

- [ ] Confirm every resource is free for the project duration. Use Kind locally for tests. If deploying on AWS, verify account eligibility, capacity, credits, storage, public address and traffic costs before provisioning K3s. Have a free fallback with a public evaluator endpoint.
- [ ] Commit Deployments, image versions, replicas, resource sizing, ports, readiness and liveness probes. Use ClusterIP for private services, persistent volumes for state and Ingress or another permitted public entry point for evaluators.
- [ ] Apply ConfigMaps and runtime Kubernetes Secrets without storing secret values in Git. Use separate service credentials and restrict access. Keep database, admin internals and metrics endpoints private.
- [ ] Verify application rollout capacity, readiness and graceful shutdown. Use rolling updates with no unavailable replicas for the public path. Isolate schema migration from replica startup, run it once and verify compatibility with the previous release. Prove rollback and continuity from outside the cluster.

Task 2.3 local implementation and verification are recorded in the [Kubernetes evidence report](../evidence/phase-2-task-2.3.md). The isolated three-node Kind cluster currently has all application replicas ready, private stateful services with bound PVCs, completed migration and storage setup Jobs, and Traefik ingress on loopback port 8088. External API/frontend/authentication, storage persistence after pod recreation, and a zero-failure upgrade/rollback probe were exercised. PR #2 was merged into `development`; AWS K3s configuration and CloudShell scripts are prepared on `feature/aws-deployment`, but no AWS credentials, resources, public URLs or live verification evidence were used or created. AWS deployment remains blocked pending owner approval, account-admin IAM review, CloudShell preflight, a controlled domain/DNS and private GHCR image publication. See [AWS K3s preparation](aws-k3s.md) and its [evidence register](../evidence/task-2.3/aws/README.md). Known Task 2.3 limitations remain: AI inference returns HTTP 501, admin MFA is incompletely verified, and seven moderate dependency advisories were recorded. Automated GHCR publication remains pending Task 2.4.

## 2.4 and 2.5 Delivery and live evaluation

- [ ] Add .github/workflows/cicd.yml with PR checks and a push-to-main trigger for reviewed merges. Run lint, unit tests, image builds and Trivy or Docker Scout. Only successful trusted main runs can publish and deploy. Keep deploy credentials out of untrusted PR jobs.
- [ ] Automatically update live Kubernetes workloads and wait for rollout success. Verify the public URL, record the deployed revision and handle failed rollout. No manual restarts or manual deployment steps.
- [ ] Display App Version: v1.0.0 in the live UI or API. During evaluation change it via reviewed PR to App Version: v1.0.1 - Live Change Verified. Keep a public endpoint probe running during the rollout. Record HTTP failures, response versions, rollout status and timestamps. Verify the new value publicly without downtime.

## 2.6 Observability

- [ ] Instrument /metrics for request totals, response duration histograms and errors. Scrape application, pod and node metrics continuously through Prometheus.
- [ ] Collect stdout and stderr across all pods in Loki. Verify the course accepts Grafana Alloy as the Grafana log collector before choosing it in place of Promtail. Avoid sensitive data and unbounded label values.
- [ ] Deliver Grafana panels for request rate, P95 and P99 latency, HTTP 5xx rate, CPU and memory, and searchable live Loki logs. Trigger and resolve one automated alert, for example HTTP 5xx above 5% for two minutes, using controlled test traffic.

## Submission evidence

1. Public repository URL with the complete application, Dockerfiles, manifests and workflow.
2. Public live application HTTP or HTTPS URL verified outside the development network.
3. Public Grafana dashboard or exported dashboard JSON plus screenshots of live metrics and Loki streams.
4. High-resolution diagram showing GitHub, CI/CD, registry, Kubernetes, public entry and observability data flows.
5. One unedited 3-5 minute video showing the working MVP, reviewed version change, automated delivery, live updated URL and monitoring changes. Rehearse with actual pipeline timings.
6. Root README with setup, API documentation, architecture and individual team contributions.

Marking weights are 25 for containerization and orchestration, 25 for CI/CD and live verification, 25 for observability, 15 for MVP functionality and 10 for documentation and video.
