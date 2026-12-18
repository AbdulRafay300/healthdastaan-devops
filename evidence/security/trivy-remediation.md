# Trivy remediation evidence

Updated 2026-12-19 on `feature/phase2-completion-audit`. The latest completed image scan is GitHub Actions [run 50388619150](https://github.com/AbdulRafay300/healthdastaan-devops/actions/runs/50388619150), commit `0dec9f3f22d52600b77403fa920a04d4035bb4dd`. Application checks passed. Image gates correctly failed because the then-current images contained HIGH/CRITICAL findings. JSON report artifacts were uploaded for all image jobs even when the gate failed.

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

## Pending confirmation

These image builds and tests do not prove that Trivy's HIGH/CRITICAL gate passes. A new PR Actions run is required to scan the rebuilt sources and publish fresh JSON artifacts. Any remaining findings must be reviewed from that run, with exceptions requested only if an upstream fix is unavailable and approval is obtained. Do not treat the previous counts as current scan results.

The Task 2.2 baseline's seven moderate advisories remain recorded. They are distinct from the new current backend npm audit count above and are not silently represented as fixed.
