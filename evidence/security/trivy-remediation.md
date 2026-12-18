# Trivy remediation evidence

## Release verification

[PR run 50403739716](https://github.com/AbdulRafay300/healthdastaan-devops/actions/runs/50403739716) at `b0e7b82` passed all three application check jobs and nine image scans: backend, AI, web, admin, Flutter web, gateway, migration, MinIO and MinIO initialization. PostgreSQL reported 30 HIGH and 1 CRITICAL findings in `gosu`'s Go standard library. FHIR reported 13 HIGH and 6 CRITICAL findings. Both gates failed and published their JSON reports.

The PostgreSQL candidate `hd-devops-postgres:security-20261219-r3` rebuilds `gosu` 1.20 from pinned upstream source using Go 1.27.5 and preserves Helm's UID/GID 999. It started via the official entrypoint with the Helm `PGDATA` path, SCRAM host auth, no network and tmpfs for data and credentials. The database initialized pgvector 1.0.0 and pgcrypto 1.3. Both created application roles had `rolsuper=f` and `rolbypassrls=f`. Trivy 0.70.0 scanned the exported image archive with `--scanners vuln --severity HIGH,CRITICAL --exit-code 1` and exited 0. The Alpine and Go binary results each contained zero matching findings. [Browser capture of the Trivy report](../phase-4/trivy-postgres-report.png)

The smoke test covers an empty data directory. The existing local Compose database reports `en_US.utf8` for collation and character classification. The previous image uses glibc and this candidate uses musl. The automatic release script retains the existing Helm PostgreSQL image. A separate change to that image requires checking the target locale and rehearsing backup restore on a disposable instance. [PostgreSQL collation documentation](https://www.postgresql.org/docs/16/collation.html)

### FHIR source rebuild

The 19 findings and scanner-reported fixed versions are in [the FHIR finding inventory](fhir-findings-run-50403739716.csv). The upstream `hapiproject/hapi:latest` manifest still resolves to the existing pin `sha256:08afec00897a5813b165ff2e8b03ca075986493518bd7a279b9f7c0b89de152f`. No drop-in vendor update was identified. A glibc update could address two OS findings, and the Trivy report lists fixed Tomcat and OpenTelemetry versions. The report lists no Debian fix for nine `libexpat1` and `libuuid1` rows, and its suggested Guava coordinate is the Android flavor for a JRE dependency. Updating individual JARs does not establish a compatible HAPI distribution or resolve its OS findings. [HAPI FHIR starter distribution](https://hapifhir.github.io/hapi-fhir-jpaserver-starter/)

The owner authorized one bounded source rebuild. The candidate builds HAPI starter `v9.0.0-1` from its published image's source revision `f92bae7270959181d4a9cb04b997a9bf7d7d02fc`. It uses Tomcat 11.0.30, GraphQL Java 24.5 (bundled Guava 33.8.0-jre), and an updated Temurin 21 Alpine runtime. The existing entrypoint and manifests do not load the optional OpenTelemetry agent, so the candidate omits that JAR.

The candidate ran as UID/GID 65532 with dropped capabilities, no network and a tmpfs H2 database. `/fhir/metadata` returned FHIR R4 `CapabilityStatement` 4.0.1. A synthetic Patient was created and read. A separate smoke container opted into GraphQL and read the synthetic Patient via `$graphql` with HTTP 200. The chart retains upstream GraphQL defaults. Trivy 0.70.0 scanned the full Alpine and Java artifact inventories with the unchanged HIGH/CRITICAL threshold and exited 0 with zero matching findings. The verified source build is now the `fhir` target. See the [report capture](../phase-4/trivy-postgres-report.png) for PostgreSQL and the Actions artifacts for branch-wide results.

## Previous pushed-image scan (run 50398639401)

| Image | HIGH | CRITICAL | Remediation in the current worktree |
|---|---:|---:|---|
| AI | 49 | 0 | Rebased runtime on pinned Python 3.12 Alpine 3.23 and applies Alpine updates. |
| PostgreSQL | 101 | 2 | Rebased PostgreSQL 16 on pinned Alpine 3.23, compiles pinned pgvector 1.0.0, and applies Alpine updates. |
| Migration | 32 | 2 | Removes unused global npm/corepack from the migration runtime. |
| FHIR | 13 | 6 | Updated the upstream HAPI image pin. The OS and bundled Java dependency findings persisted on the next scan. |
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

Backend, web and admin lint/type checks/tests, backend build, AI `pip check`, and app Docker builds passed in the earlier round. Backend regressions: 52 suites / 443 tests. Web: 16 files / 96 tests. Admin: 17 files / 78 tests. MinIO `mc` was rebuilt from upstream commit `77f82e18b5401a65958f1619df6ebb994634bd88` with fixed Go module versions. Upstream Go tests passed with GNU coreutils in the builder. The earlier PostgreSQL Trixie build compiled pgvector 1.0.0 from pinned commit `5ffa949c3f286ec8fe3b37ec4c17dd24d2522afc`. Its network-disabled tmpfs smoke test created the extension successfully. The upstream FHIR image identifies itself as starter v9.0.0-1 in its OCI metadata. The earlier npm audit reported zero findings for web/admin and 13 moderate plus one low for the backend dependency tree.

The previous failed MinIO build exposed a missing explicit `golang.org/x/crypto` / `x/text` compatibility update; those were corrected from Go's resolver output. The next run then exposed the Alpine `ls` behavior mismatch in an upstream test. Those are resolved in the final successful MinIO builder run. The previous PostgreSQL build lacked `ca-certificates` in its compile stage; the explicit build dependency fixed pinned-source TLS fetch and the complete image build passed.

## Verification and remaining gate

Local builds of AI, PostgreSQL/pgvector, migration, Flutter web, gateway and MinIO initialization passed. The current image metadata reports AI 39,983,305 bytes (`10001:10001`), PostgreSQL 121,076,876 bytes (`postgres`), migration 154,074,017 bytes (`node`), Flutter web 52,660,330 bytes (`101:101`), gateway 33,766,890 bytes (`101:101`) and MinIO initialization 12,596,953 bytes (`65532:65532`). A network-disabled, tmpfs-only PostgreSQL smoke container created pgvector 1.0.0 without accessing a persistent volume or Compose database. Relevant app regressions and image scan gates must be verified on the pushed commit; completed suites are listed in the historical baseline section below and are not repeated here.

The release gate still depends on a fresh PR scan. The clean PostgreSQL and FHIR results above are from the local scanner.

The Task 2.2 baseline's seven moderate advisories remain recorded. They are distinct from the new current backend npm audit count above and are not silently represented as fixed.
