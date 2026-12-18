# Phase 2 Task 2.2 verification

Verified on 2026-12-17 on Windows PowerShell 5.1 with Docker Desktop Linux amd64, Engine 29.5.2, and Compose v5.1.3. Repository branch `feature/docker-foundation`.

```powershell
.\scripts\Initialize-DevOpsSecrets.ps1
docker compose up --build -d --wait
.\scripts\Verify-DevOps.ps1 -Recreate
docker compose ps -a
docker compose images
```

## Running images

All images below use local tag `1.0.0`. Sizes are the values reported by `docker compose images`.

| Container and image | Size | Result |
| --- | ---: | --- |
| `hd-devops-backend` | 105 MB | Healthy, PID 1 non-root |
| `hd-devops-ai` | 69.9 MB | Healthy, PID 1 non-root |
| `hd-devops-web` | 84.7 MB | Healthy, PID 1 non-root |
| `hd-devops-admin` | 87 MB | Healthy, PID 1 non-root |
| `hd-devops-mobile-web` | 39.9 MB | Healthy, PID 1 non-root |
| `hd-devops-postgres` | 171 MB | Healthy |
| `hd-devops-minio` | 64.9 MB | Healthy |
| `hd-devops-minio-init` | 23.3 MB | Exited 0 |
| `hd-devops-db-migrate` | 149 MB | Exited 0 |
| `hd-devops-fhir` | 437 MB | Healthy |
| `hd-devops-gateway` | 21 MB | Healthy, PID 1 non-root |

## Executed checks

| Area | Result | Observed |
| --- | --- | --- |
| Loopback and network isolation | PASS | Only the gateway had host bindings, all on `127.0.0.1`. It was the sole member of `hd-devops_ingress`. Each member of the three internal networks belonged to project `hd-devops`. Named state volumes were `hd-devops_postgres`, `hd-devops_minio`, and `hd-devops_fhir`. |
| PostgreSQL and migrations | PASS | PostgreSQL 16, vector extension installed, 28 finished Prisma migrations, and a repeat migration run with no pending changes. API login was `healthdastaan_app` in `hd_devops`, with NOBYPASSRLS and no schema creation, migration-history updates, or audit-log updates. Forced patient RLS returned zero rows without context, one matching row with the transaction's patient identity, and zero again after the transaction. |
| Backend and frontends | PASS | Backend liveness returned DB and AI healthy. Readiness returned HTTP 200. Chrome reached Flutter onboarding and called the loopback API from the Flutter origin. The web status page reported backend connectivity through its BFF. The expected CORS origin worked and an unrelated origin received no allow-origin header. |
| Authentication | PASS | Web organization staff signed in, received a Secure and HttpOnly session cookie, and fetched the current session through the web BFF. Admin sign-in returned the mandatory MFA challenge in a Secure and HttpOnly cookie. Two patient accounts signed in independently. A PHR request without authentication received HTTP 401. |
| Patient PHR and private storage | PASS | The signed-in patient fetched their own PHR and timeline and uploaded a synthetic PNG to the private MinIO bucket through the API. The downloaded bytes matched. A second patient could not download the same document. |
| HAPI FHIR | PASS | The private FHIR endpoint returned metadata, and the application's outbox delivered the uploaded synthetic DocumentReference with its patient reference. |
| Persistence | PASS | PostgreSQL and MinIO had new container IDs and retained their original named volumes. Backend readiness recovered and the same authenticated document download returned identical bytes. |
| Generated secrets | PASS | Secret files were ignored by Git. Their values were absent from Compose output, image configuration metadata, and the inspected stack logs. The logs showed no JWT-shaped values. |

## Regression checks

| Suite | Result |
| --- | --- |
| Backend Jest | PASS, 441 tests across 51 suites |
| Web Vitest | PASS, 95 tests across 15 suites |
| Admin Vitest | PASS, 78 tests across 17 suites |
| Flutter | PASS, 204 tests |
| AI pytest | PASS, 2 tests |
| Backend, web and admin ESLint | PASS |
| PowerShell syntax, Compose rendering and Git diff whitespace | PASS |

The admin authentication check covered the challenge. TOTP enrollment and native mobile installation were outside this run. AI inference routes in the imported service return HTTP 501. The Flutter browser requested its engine's fallback font CDN while external DNS was blocked, and onboarding still loaded. [Flutter web initialization documentation](https://docs.flutter.dev/platform-integration/web/initialization)

The backend package install reported seven moderate npm advisories. Dependency upgrades and registry publishing remain subsequent work.
