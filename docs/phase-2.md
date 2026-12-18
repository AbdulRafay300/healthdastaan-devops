# HealthDastaan Phase 2 implementation and evidence

Use this register with the four-page Phase 2 MVP submission guide. A checked item needs a commit, run URL, reproducible test result or screenshot. Keep credentials and sensitive logs out of all evidence. A successful image build alone cannot prove live deployment.

## 2.1 Repository and review

- [x] Dedicated DevOps repository with imported application sources in src at commit 6aa0767.
- [ ] Confirm the Phase 1 product and identify the MVP journey to demonstrate using only synthetic records.
- [ ] Review the published tree and history for credentials, including the admin sanitizer test. The flagged web archive was omitted. Remove or rotate any real exposed secret before publication. A public release needs permission for all included source and assets.
- [x] Make the dedicated repository public. Verify its public URL while signed out. Check that src, docker, k8s, .github/workflows and monitoring contain tracked deliverables. Empty local directories are absent from GitHub.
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

Task 2.3 local implementation and verification are recorded in the [Kubernetes evidence report](../evidence/phase-2-task-2.3.md). The isolated three-node Kind cluster has all application replicas ready, private stateful services with bound PVCs, completed migration and storage setup Jobs, and Traefik ingress on loopback port 8088. Existing verification exercised local APIs, frontend/authentication flows, storage persistence, pod recovery and an upgrade/rollback probe. The owner reports an existing AWS K3s evaluation deployment; the HTTPS endpoints returned 200 during a recorded external check. The HTTP redirect currently advertises port 8443 and has not yet been fixed on the live node. Current account credits and spend are blocked on CloudShell access. See [AWS K3s operations](aws-k3s.md) and its [evidence register](../evidence/task-2.3/aws/README.md). Known Task 2.3 limitations remain: AI inference returns HTTP 501, admin MFA is incompletely verified, and seven moderate dependency advisories were recorded.

## 2.4 and 2.5 Delivery and live evaluation

- [ ] Review and merge the implementation branch before enabling `.github/workflows/cicd.yml`. The workflow defines PR checks and a push-to-main pipeline with pinned actions, lint/tests, image builds, Trivy reports, SHA/latest GHCR publication and restricted OIDC/SSM deployment. PR run 50388619150 executed the checks; application test jobs passed, while image security gates found HIGH/CRITICAL findings and failed closed. Per-image Trivy JSON artifacts are available. Affected images and application regression checks now pass locally; a fresh PR scan is still required before this item can pass. Administrator IAM/Environment setup remains required.
- [ ] Automatically update live Kubernetes workloads and wait for rollout success. Verify the public URL, record the deployed revision and handle failed rollout. No manual restarts or manual deployment steps.
- [ ] Deploy the initial `App Version: v1.0.0` footer through the reviewed pipeline, then create a separate reviewed version PR for exactly `App Version: v1.0.1 - Live Change Verified`. The current actual homepage screenshot is [`before.png`](../evidence/phase-4/before.png); the label is absent from the deployed site. No version deployment or continuous rollout measurements have run yet.

## 2.6 Observability

- [x] The backend defines a private `/metrics` listener with request totals, duration histograms and bounded route labels. Targeted unit tests pass; only Prometheus in the monitoring namespace is allowed to scrape port 9464.
- [x] Grafana Alloy, Loki, Prometheus, Node Exporter and kube-state-metrics are installed in the dedicated local Kind profile. The backend has two healthy scrape targets; all configured targets are healthy; node and pod metrics are present; Grafana and Loki access is private.
- [x] The dashboard includes request rate, P95/P99, 5xx count/ratio, CPU/memory, availability/restarts and Loki logs. A `promtool` test using synthetic metric series verified the traffic guard, pending period, firing threshold and resolution. The live local rule remains inactive under healthy traffic; Alertmanager delivery and an actual runtime alert injection were not exercised. Alloy rubric acceptance remains for instructor confirmation.

## Submission evidence

1. Public repository URL with the complete application, Dockerfiles, manifests and workflow.
2. Public live application HTTP or HTTPS URL verified outside the development network.
3. Public Grafana dashboard or exported dashboard JSON plus screenshots of live metrics and Loki streams.
4. High-resolution diagram showing GitHub, CI/CD, registry, Kubernetes, public entry and observability data flows.
5. One unedited 3-5 minute video showing the working MVP, reviewed version change, automated delivery, live updated URL and monitoring changes. Rehearse with actual pipeline timings.
6. Root README with setup, API documentation, architecture and individual team contributions.

The current feature branch has a persistent [rubric tracker](phase-2-rubric-tracker.md), [monitoring guide](monitoring.md), [CI/CD guide](ci-cd.md), [architecture source](architecture-phase2.md), and [live-update plan](live-update.md). A demo-video recording is not available from this workstation; a script and shot sequence are pending an actual automated rollout that can be recorded.

Marking weights are 25 for containerization and orchestration, 25 for CI/CD and live verification, 25 for observability, 15 for MVP functionality and 10 for documentation and video.
