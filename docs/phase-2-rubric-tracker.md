# Phase 2 completion tracker

Updated 2026-12-19 after PR #5 merged into `development` at `28c9a50e6be2799beb9228dfbf847275bb65dd3f`. The [evidence index](../evidence/README.md) identifies the captures and verification gaps.

Status key: **PASS** = executed evidence; **PARTIAL** = delivered in part or a remaining verification gap; **BLOCKED** = requires external permission, credential, approval or unavailable capability; **NOT STARTED** = no implementation/evidence.

| Rubric area | Weight | Baseline | Evidence / gap |
|---|---:|---|---|
| Containerization and orchestration | 25 | PASS | Reuse Task 2.2 evidence (820 regression tests, 11 independent containers/jobs) and Task 2.3 evidence (three Ready Kind nodes, five stateless Deployments at 2/2, three stateful workloads at 1/1, PVC persistence and rollout/rollback checks). On 2026-12-19 the isolated Kind chart was updated for backend metrics and local routing; backend remains 2/2, database/FHIR/minio StatefulSets remain 1/1, and local HTTP web/API/admin/mobile endpoints returned 200. Existing Compose services and volumes were not modified. See [Task 2.2](../evidence/phase-2-task-2.2.md), [Task 2.3](../evidence/phase-2-task-2.3.md) and [monitoring evidence](../evidence/phase-5/verification.md). |
| CI/CD and live change | 25 | PARTIAL | PR run 50408997523 passed all 14 checks. Independently approved PR #4 merged into protected `main`. Main run 50414138122 published all 11 image tag pairs. PR #5 merged the corrected immutable OIDC subject template into `development`, while the live role still trusts the legacy subject. PR #6 proposes the separate v1.0.1 label and awaits checks and independent review. The live UI baseline and version change require the exact trust update and successful automatic deployment. See the [release record](../evidence/phase-4/verification.md). |
| Observability | 25 | PARTIAL | Dedicated local Prometheus/Grafana/Loki/Alloy is verified. The screenshots cover `/metrics`, backend and infrastructure targets, request rate, P95/P99, 5xx, CPU/memory, and Loki log metadata. The retained `promtool` Job passed pending, firing and resolution assertions with synthetic counters. Instructor acceptance of Alloy is pending. The repository's rubric asks for a public dashboard or a dashboard JSON export plus screenshots. See the [evidence index](../evidence/README.md) and [dashboard JSON](../monitoring/prometheus/dashboard.json). |
| MVP functionality | 15 | PARTIAL | Reuse Task 2.3's synthetic sign-in, patient PHR, authorization, private object-storage and persistence evidence. Current local web/API/admin/Flutter ingress returned 200; readiness reported DB/HAPI `ok`, RLS enforced, app role not superuser and `BYPASSRLS=false`. Known limitations remain: AI inference HTTP 501 and incomplete admin MFA verification. See [Task 2.3 evidence](../evidence/phase-2-task-2.3.md). |
| Documentation and demo | 10 | PARTIAL | README links the public repository, live site, architecture, dashboard export and screenshot index. The project owner handles the demo video. The v1.0.0 and v1.0.1 release screenshots remain gated by reviewed delivery. |

**Weighted coverage:** 25/100 is fully evidenced at the five-category level. The remaining 75 points have partial evidence. The rubric provides no per-item scoring weights, so this is a conservative evidence total rather than an estimated grade.

## Audit facts and blockers

- The evaluation repository is public. `main` contains protected promotion PR #4; `development` contains implementation PR #3 and OIDC-template PR #5. Existing GHCR project packages remain private.
- Public web, admin, mobile and readiness returned HTTPS 200. Readiness reported API version `1.0.0`, DB/HAPI healthy, RLS enforced and `bypassRls=false`. The Traefik correction made GET and POST redirect to standard HTTPS. The reviewed UI version footer has yet to deploy.
- The local change was restricted to Kind context `kind-hd-devops`, namespace `hd-devops`, and dedicated namespace `monitoring`; it rebuilt only `hd-devops-backend:obs-20261219-r2` (105,869,381 bytes, runtime user `node`) and loaded it into the dedicated Kind cluster. Compose containers, databases and PVCs were not reset or modified. `kubectl top` remains unavailable because the Kubernetes Metrics API is not installed; Prometheus supplies node/pod metrics instead. The local chart uses loopback HTTP, separate from the live HTTPS evaluation host.
- GitHub CLI lacks `read:packages`; its package-list request returned HTTP 403. GitHub Secret Scanning and push protection are disabled. A redacted Gitleaks all-ref scan examined 10 commits / ~10.49 MB and found 17 heuristic matches in test/documentation placeholders; see [sanitized credential audit](../evidence/security/credential-audit.md). No external token validity or revocation check is available.
- Authenticated CloudShell confirmed the evaluation node registration and installed the scoped OIDC role and fixed SSM document. SSM verified all application replicas, the persistent volumes and the certificate before staging the reviewed release files. Billing is outside the release evidence.
- The initial main push workflow published all 11 `latest` and full SHA tag pairs after the repository received Actions Write permission on its existing private packages. The deployment job then failed before SSM at AWS OIDC role assumption. GHCR package API access from the local CLI still requires `read:packages`; the tag evidence comes from successful publish logs.
- Existing PostgreSQL data, credentials and PVCs were preserved. The staged release script retains the deployed PostgreSQL image. The signed-out public baseline predates the UI version footer. The pre-existing untracked Task 2.3 screenshot remains outside the submission index.

## Next safe sequence

1. Have an authorized non-root IAM administrator apply only the exact immutable-subject trust correction to `HDDevOpsGitHubDeploy`, then retry only the failed deployment job.
2. Capture the automatically deployed UI v1.0.0 baseline.
3. Promote PR #6 under independent review, capture the automatic rollout, and retain the public availability samples.
