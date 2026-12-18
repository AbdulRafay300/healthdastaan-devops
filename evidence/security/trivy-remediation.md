# Trivy remediation evidence

Updated 2026-12-19 on `feature/phase2-completion-audit`. The latest completed scan is GitHub Actions [run 50398639401](https://github.com/AbdulRafay300/healthdastaan-devops/actions/runs/50398639401), commit `e657532330dfcdb47d82eff625f56a577b180e98`. Application quality checks passed. The image gate correctly failed closed. Its Trivy reports are uploaded even when a scan fails; the sanitized per-package HIGH/CRITICAL findings are in [CSV evidence](trivy-findings-run-50398639401.csv). Fresh images built from the uncommitted remediation below still need a CI scan; the figures in this report are from the previous pushed images, not those local rebuilds.

## Latest pushed-image scan (run 50398639401)

| Image | HIGH | CRITICAL | Remediation in the current worktree |
|---|---:|---:|---|
| AI | 49 | 0 | Rebased runtime on pinned Python 3.12 Alpine 3.23 and applies Alpine updates. |
| PostgreSQL | 101 | 2 | Rebased PostgreSQL 16 on pinned Alpine 3.23, compiles pinned pgvector 1.0.0, and applies Alpine updates. |
| Migration | 32 | 2 | Removes unused global npm/corepack from the migration runtime. |
| FHIR | 13 | 6 | Updated immutable HAPI image pin. Remaining Debian OS and bundled Java dependency findings need a fresh scan; do not suppress the gate or replace HAPI libraries outside a compatible upstream release. |
| Gateway | 13 | 6 | Uses pinned nginx-unprivileged 1.30.1 Alpine 3.23 with package updates. |
| MinIO initialization | 6 | 0 | Uses Go 1.27.5 builder, addressing the reported Go standard-library CVEs. |
| Flutter web | 13 | 6 | Uses pinned nginx-unprivileged 1.30.1 Alpine 3.23 with package updates. |

The CI run's 249 HIGH/CRITICAL package rows are preserved in the CSV with CVE, package, installed/fixed versions, severity, target and title. Do not interpret those old-image findings as scan results for the revised worktree. Backend, web, admin and MinIO gates passed in run 50398639401.

## Previous scan findings

The sanitized [CSV report](trivy-findings-run-50388619150.csv) records all 546 HIGH/CRITICAL package findings across the 11 images, including CVE, package, installed version, available fixed version, image, OS and scanner title. It contains 217 unique CVE IDs. Per-image counts:

| Image | HIGH | CRITICAL |
|---|---:|---:|
| backend | 12 | 0 |
| AI | 51 | 0 |
| PostgreSQL | 109 | 2 |
| web | 20 | 0 |
| admin | 20 | 0 |
| migration | 44 | 2 |
| Flutter web | 66 | 3 |
| MinIO | 0 | 0 |
| MinIO initialization | 58 | 2 |
| FHIR | 76 | 12 |
| gateway | 66 | 3 |

## Local remediation and verification

The following local image builds completed on 2026-12-19 and remain tagged `:security-20261219`. Sizes below are the byte counts from Docker image `.Size` (local image size, not registry-compressed size); runtime identities are the configured `USER` values.

| Image | Build | Size | Runtime user |
|---|---|---:|---|
| backend | PASS | 107,238,973 bytes | `node` |
| AI | PASS | 70,663,608 bytes | `10001:10001` |
| web | PASS | 88,548,662 bytes | `nextjs` |
| admin | PASS | 90,801,222 bytes | `nextjs` |
| Flutter web | PASS | 52,732,496 bytes | `101:101` |
| PostgreSQL with pgvector | PASS | 177,509,381 bytes | `postgres` |
| MinIO initialization | PASS | 12,578,330 bytes | `65532:65532` |
| FHIR | PASS | 467,211,736 bytes | `65532:65532` |
| gateway | PASS | 33,839,088 bytes | `101:101` |

Backend, web and admin lint/type checks/tests, backend build, AI `pip check`, and app Docker builds passed during this turn. Backend regressions: 52 suites / 443 tests. Web: 16 files / 96 tests. Admin: 17 files / 78 tests. MinIO `mc` was rebuilt from upstream commit `77f82e18b5401a65958f1619df6ebb994634bd88` with fixed Go module versions; all upstream Go tests passed after adding GNU coreutils to the build-only stage because Alpine BusyBox `ls` returned a different status than the upstream test expects. PostgreSQL was rebuilt on the pinned Debian Trixie PostgreSQL 16 image with pgvector 1.0.0 compiled from pinned commit `5ffa949c3f286ec8fe3b37ec4c17dd24d2522afc`. A network-disabled, tmpfs-only smoke container initialized the new database and successfully ran `CREATE EXTENSION vector` (version 1.0.0); it did not connect to or alter the Compose database. FHIR is pinned to upstream HAPI FHIR 8.12.2's immutable digest. Existing frontend/API regression tests passed after lockfile fixes; npm audit reports zero findings for web/admin and 13 moderate plus one low for the backend dependency tree.

The previous failed MinIO build exposed a missing explicit `golang.org/x/crypto` / `x/text` compatibility update; those were corrected from Go's resolver output. The next run then exposed the Alpine `ls` behavior mismatch in an upstream test. Those are resolved in the final successful MinIO builder run. The previous PostgreSQL build lacked `ca-certificates` in its compile stage; the explicit build dependency fixed pinned-source TLS fetch and the complete image build passed.

## Verification and remaining gate

Local builds of AI, PostgreSQL/pgvector, migration, Flutter web, gateway and MinIO initialization passed. The current image metadata reports AI 39,983,305 bytes (`10001:10001`), PostgreSQL 121,076,876 bytes (`postgres`), migration 154,074,017 bytes (`node`), Flutter web 52,660,330 bytes (`101:101`), gateway 33,766,890 bytes (`101:101`) and MinIO initialization 12,596,953 bytes (`65532:65532`). A network-disabled, tmpfs-only PostgreSQL smoke container created pgvector 1.0.0 without accessing a persistent volume or Compose database. Relevant app regressions and image scan gates must be verified on the pushed commit; completed suites are listed in the historical baseline section below and are not repeated here.

The current worktree does not establish a clean HIGH/CRITICAL gate. A new PR Actions run is required to scan the revised sources and publish fresh JSON reports. FHIR findings are a known blocker pending compatible upstream fixes or a narrowly scoped human-approved exception. Never lower the gate or describe the old run's findings as resolved before that scan.

The Task 2.2 baseline's seven moderate advisories remain recorded. They are distinct from the new current backend npm audit count above and are not silently represented as fixed.
