# HealthDastaan DevOps local Docker stack

Last updated 2026-12-17.

## Start on Windows

Use Docker Desktop with Linux containers, Docker Compose v2 or later, and Windows PowerShell 5.1. Run from the root of this repository.

```powershell
.\scripts\Initialize-DevOpsSecrets.ps1
docker compose up --build
```

To return to the shell after startup, use `docker compose up --build -d --wait`. Docker builds download the locked application dependencies and the Flutter SDK. The first Flutter build downloads an approximately 1.5 GB compressed SDK archive. The runtime image contains the web bundle and Nginx.

The secret initializer creates random credentials in the Git-ignored `.env.secrets` directory, restricts the directory to the current Windows account, and keeps existing files on repeat runs. Keep those files alongside the existing local volumes. For port and image overrides, copy the root `.env.example` to `.env`. That template contains public settings only.

Ports 3000 and 4000–4003 must be free on loopback with the defaults. Check without interrupting existing containers.

```powershell
[System.Net.NetworkInformation.IPGlobalProperties]::GetIPGlobalProperties().GetActiveTcpListeners() |
    Where-Object Port -In 3000,4000,4001,4002,4003
```

| Endpoint | Default URL |
| --- | --- |
| Backend liveness | http://localhost:4000/v1/health |
| Backend readiness | http://localhost:4000/v1/health/ready |
| Web portal and status | http://localhost:4001 and http://localhost:4001/status |
| Admin portal | http://localhost:4002 |
| Flutter web demo | http://localhost:4003 |
| Flutter dev API alias | http://localhost:3000/v1 |

Use `localhost` in the browser for the web and admin portals, which keep their existing Secure, HttpOnly session cookies. The Flutter web bundle is for synthetic demonstrations. It uses the client's existing dev loopback API rule on port 3000 and in-memory web authentication. An explicit HTTPS API origin is required for staging or production builds.

## Service isolation

The project, all container names, and all named networks and volumes use `hd-devops`. The loopback gateway forwards only to the four application endpoints. It is the sole service on the ingress bridge. The private `edge`, `data`, and `integrations` networks keep application traffic, PostgreSQL, MinIO, HAPI FHIR, and AI behind the gateway. Backend and server-side portal requests use Compose service DNS. The web portal uses `WEB_PUBLIC_ORIGIN` as its exact CSRF origin behind the gateway. Browser calls use the same-origin portal BFFs or the allowlisted Flutter dev API origin.

PostgreSQL 16 initializes in its own named volume with vector and pgcrypto. A one-shot migration job uses `hd_devops_migrate`, the schema owner, and applies the checked-in Prisma migrations before seeding with generated demo credentials. The API uses `healthdastaan_app`, a separate NOBYPASSRLS login with domain DML and no schema creation or migration-history access. The original Prisma RLS policies are applied from the repository. The MinIO initialization job creates a private bucket and a separate account limited to its objects. HAPI uses its own local H2 volume and serves the API readiness dependency. The private AI container exposes the imported service skeleton. Its inference endpoints return HTTP 501, so the default stack has no Ollama dependency.

Stop the stack with `docker compose stop`. This keeps the containers and all named volumes. The standalone database configuration in `compose.db.yaml` and `scripts/Test-Phase2Database.ps1` is the earlier foundation smoke test. Use the root Compose stack for Task 2.2 migrations, synthetic seeds, and integration verification.

## Synthetic accounts and verification

| Account | Portal | Password file in `.env.secrets` |
| --- | --- | --- |
| `patient.one@example.invalid` | Flutter or mobile API | `demo_patient` |
| `patient.two@example.invalid` | Flutter or mobile API | `demo_patient_two` |
| `staff@example.invalid` | Web organization portal | `demo_staff` |
| `admin@example.invalid` | Admin portal | `demo_admin` |

The admin portal requires TOTP enrollment at first sign-in. The synthetic seed does not send email or SMS. The verifier keeps credentials and returned tokens in memory and prints assertions only.

```powershell
docker compose ps -a
.\scripts\Verify-DevOps.ps1
.\scripts\Verify-DevOps.ps1 -Recreate
```

Run the last command in place of the preceding verifier if testing persistence. It recreates only the DevOps PostgreSQL and MinIO containers, checks for new container IDs and the same volume names, then rereads the same synthetic document through the authenticated API. Each run creates a synthetic document as part of the test.

## Image names and future deployments

Compose tags local images `hd-devops-<service>:1.0.0`. For a future GHCR build, set `HD_IMAGE_PREFIX=ghcr.io/abdulrafay300/healthdastaan-devops` and `HD_IMAGE_TAG=sha-<full-commit-sha>`, yielding names such as `ghcr.io/abdulrafay300/healthdastaan-devops-backend:sha-<full-commit-sha>`. Use `HD_APP_VERSION` for the semver presented by the API and AI service. Build arguments contain only public endpoints and locale settings.

A future Kubernetes workload can use the same application entrypoints and health endpoints with runtime environment variables populated from Kubernetes Secrets, its own DNS, and a single migration job. Keep privileged initialization credentials outside application pods. Configure the public endpoints and TLS at deployment, including the Flutter build-time API origin. This local configuration targets Docker Desktop Linux x86-64.

The [Kind and Helm guide](../docs/kubernetes.md) documents the separate local Kubernetes cluster and its port 8088 ingress. Compose ports and resources are left in place when the Kind deployment is started.
