# HealthDastaan DevOps

DevOps Phase-2 MVP Project

[Public repository](https://github.com/AbdulRafay300/healthdastaan-devops) · [Live evaluation site](https://13-229-235-189.sslip.io/) · [Architecture details](docs/architecture-details.md) · [Architecture diagram](docs/architecture/HealthDastaan_DevOps_Architecture.png) · [Screenshot index](evidence/README.md) · [Grafana dashboard JSON](monitoring/prometheus/dashboard.json)

## Application Components

- Backend - NestJS, PostgreSQL and Python AI service
- Web - Next.js
- Admin - Next.js
- Mobile - Flutter

## Repository guide

| Area | Contents |
| --- | --- |
| [`src/`](src/) | Application source for the backend, web, admin and mobile clients |
| [`charts/healthdastaan/`](charts/healthdastaan/) | Reusable Helm workloads, services, ingress, probes and storage |
| [`k8s/`](k8s/) | Kind cluster, namespace and ingress-controller configuration |
| [`scripts/`](scripts/) | Local setup, deployment, verification and observability helpers |
| [`docs/`](docs/) | Architecture, environment, Kubernetes, monitoring and CI/CD guides |
| [`evidence/`](evidence/) | Sanitized verification records and screenshots |

The main operational paths are [Docker setup](docker/README.md), [local Kind deployment](docs/kubernetes.md), [AWS K3s deployment](docs/aws-k3s.md), [observability](docs/monitoring.md), and [CI/CD](docs/ci-cd.md).

## Run the Phase 2 MVP locally

Prerequisites: Windows PowerShell 5.1, Docker Desktop running Linux containers, and free local ports `3000` and `4000`–`4003`. From this repository root:

```powershell
.\scripts\Initialize-DevOpsSecrets.ps1
docker compose up --build
```

Open the web portal at http://localhost:4001, admin at http://localhost:4002, or the Flutter demo at http://localhost:4003. The backend serves http://localhost:4000/v1/health/ready. Port 3000 is the Flutter dev API alias.

See [Docker setup and verification](docker/README.md) for ports, synthetic accounts, isolation, persistence, and future image tags. The backend provides a [versioned API catalogue](src/backend/docs/03-api/API_CATALOGUE.md) and [OpenAPI specification](src/backend/docs/03-api/openapi.json); readiness is `GET /v1/health/ready`. See the [Phase 2 evidence register](docs/phase-2.md) for verification status.

For the separate local Kubernetes profile, install Kind, `kubectl` and Helm, then follow the [Kind deployment guide](docs/kubernetes.md). Keep the generated `.env.secrets/` files private and use synthetic accounts only. The local monitoring stack has its own [setup and access guide](docs/monitoring.md); Grafana is private and available through an authenticated port-forward.

## AWS K3s evaluation deployment

The existing isolated K3s evaluation instance in Singapore serves the [public HTTPS site](https://13-229-235-189.sslip.io/). The release preflight verified a Ready node, ready workloads, bound volumes, and a Ready certificate. Public HTTP requests redirect to standard HTTPS. See the [live release evidence](evidence/phase-4/verification.md) and [AWS K3s guide](docs/aws-k3s.md).

| Public route | Verified endpoint |
| --- | --- |
| Web | https://13-229-235-189.sslip.io/ |
| Admin sign-in | https://admin.13-229-235-189.sslip.io/login |
| Flutter web | https://mobile.13-229-235-189.sslip.io/ |
| API readiness | https://13-229-235-189.sslip.io/v1/health/ready |

The API catalogue and OpenAPI JSON linked above document the versioned `/v1` API. Runtime Swagger UI is enabled only where its backend configuration permits it; the public documentation artifact is the checked-in specification.

## Local Kubernetes deployment

Task 2.3 uses a dedicated Kind cluster and the reusable Helm chart. It does not replace or stop the Docker Compose stack. See the [Kubernetes deployment guide](docs/kubernetes.md) for prerequisites, secret handling, URLs, verification commands, and current limitations. Run `.\scripts\Deploy-Kind.ps1` to create or update only the `hd-devops` Kind cluster.

The Kubernetes workload manifests (Deployments, StatefulSets, Services, Ingress, ConfigMap, Secrets, probes, NetworkPolicies and Jobs) are packaged as the Helm chart in [`charts/healthdastaan/templates`](charts/healthdastaan/templates). The [`k8s/`](k8s/) folder holds the namespace and Kind cluster configuration; see [`k8s/README.md`](k8s/README.md).

## DevOps stack

- Docker and Docker Compose
- Kubernetes (verified Kind cluster and existing single-node AWS K3s evaluation deployment)
- Helm
- GitHub Actions
- GitHub Container Registry
- Prometheus and Grafana
- Loki and Grafana Alloy

The stack is intentionally split by environment: Docker Compose is the simplest local application profile, Kind is the local Kubernetes and monitoring profile, and AWS K3s is the separate evaluation deployment.

See the [Phase-2 observability guide](docs/monitoring.md) for the verified private local monitoring profile and [CI/CD guide](docs/ci-cd.md) for the automatic release. Monitoring runs only in the dedicated local Kind cluster. The existing AWS K3s application now serves the reviewed v1.0.1 release through the protected-main workflow.

The [architecture details](docs/architecture-details.md) explain components, ports, protocols, trust boundaries and the separate Compose, Kind and AWS K3s flows. The [final submission checklist](docs/submission-checklist.md) identifies evidence and remaining owner tasks.

## Security and release status

PR #3 run 50408997523 passed the three application check jobs and all 11 image gates. Independently approved promotion PR #4 merged into protected `main`; baseline [run 50414138122](https://github.com/AbdulRafay300/healthdastaan-devops/actions/runs/50414138122) published all 11 GHCR SHA and `latest` tag pairs and ultimately deployed the public v1.0.0 UI. PR #5 merged the exact OIDC trust template. Independently approved PR #6 merged the separate v1.0.1 UI change into `development`, and approved promotion PR #7 merged it into `main`. [Run 50427287054](https://github.com/AbdulRafay300/healthdastaan-devops/actions/runs/50427287054) automatically deployed v1.0.1 with 44/44 successful public rollout samples. Automatic releases retain the deployed PostgreSQL image until a separate compatibility review. See the [live release evidence](evidence/phase-4/verification.md) and [Trivy remediation record](evidence/security/trivy-remediation.md). AI inference remains HTTP 501, complete admin MFA verification is pending, and Task 2.2 recorded seven moderate dependency advisories.

## Source Revisions

| Component | Main Commit |
|-----------|-------------|
| Backend | 671d003 |
| Web | 9b10f19 |
| Admin | bc840f4 |
| Mobile | b21fcbf |

## Data Policy

This project uses synthetic application data for academic demonstration.

## Recorded contributions

- **AbdulRafay300 / Abdul Rafay:** Git history records the DevOps foundation, Kubernetes and AWS implementation, workflow and evidence commits under these author labels, which share one configured email address.
- **Hassan Zahid:** Git history records the reviewed merges of implementation PR #3 into `development` and promotion PR #4 into protected `main`. The [promotion review](https://github.com/AbdulRafay300/healthdastaan-devops/pull/4) records independent approval.

This lists only contributions visible in this repository's commits and review history; it does not attribute imported application-source work to the reviewers.

## Repository Isolation

This repository is maintained independently of the original HealthDastaan FYP repositories.
