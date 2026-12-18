# HealthDastaan DevOps

DevOps Phase-2 MVP Project

[Public repository](https://github.com/AbdulRafay300/healthdastaan-devops) · [Live evaluation site](https://13-229-235-189.sslip.io/) · [Architecture](docs/architecture-phase2.md) · [Screenshot index](evidence/README.md) · [Grafana dashboard JSON](monitoring/prometheus/dashboard.json)

## Application Components

- Backend - NestJS, PostgreSQL and Python AI service
- Web - Next.js
- Admin - Next.js
- Mobile - Flutter

## Run the Phase 2 MVP locally

From this repository root on Windows PowerShell 5.1 with Docker Desktop running Linux containers:

```powershell
.\scripts\Initialize-DevOpsSecrets.ps1
docker compose up --build
```

Open the web portal at http://localhost:4001, admin at http://localhost:4002, or the Flutter demo at http://localhost:4003. The backend serves http://localhost:4000/v1/health/ready. Port 3000 is the Flutter dev API alias.

See [Docker setup and verification](docker/README.md) for ports, synthetic accounts, isolation, persistence, and future image tags. See the [Phase 2 evidence register](docs/phase-2.md) for verification status.

## AWS K3s evaluation deployment

The owner reports an existing isolated, single-node K3s evaluation stack with public HTTPS endpoints in Singapore. This workstation has no valid AWS session and does not make AWS API calls. The endpoints returned HTTP 200 over HTTPS during the recorded external check, but HTTP redirects still point to port 8443; a chart correction is prepared and awaits reviewed delivery. Current AWS credits and account usage are not verified here. See [AWS K3s guide](docs/aws-k3s.md), the [AWS evidence register](evidence/task-2.3/aws/README.md), and [CI/CD activation prerequisites](docs/ci-cd.md).

## Local Kubernetes deployment

Task 2.3 uses a dedicated Kind cluster and the reusable Helm chart. It does not replace or stop the Docker Compose stack. See the [Kubernetes deployment guide](docs/kubernetes.md) for prerequisites, secret handling, URLs, verification commands, and current limitations. Run `.\scripts\Deploy-Kind.ps1` to create or update only the `hd-devops` Kind cluster.

## Planned DevOps Stack

- Docker and Docker Compose
- Kubernetes (Kind and an owner-reported single-node AWS K3s evaluation deployment)
- Helm
- GitHub Actions
- GitHub Container Registry
- Prometheus and Grafana
- Loki and Grafana Alloy

See the [Phase-2 observability guide](docs/monitoring.md) for the verified private local monitoring profile and [CI/CD guide](docs/ci-cd.md) for workflow and manual OIDC prerequisites. Monitoring runs only in the dedicated local Kind cluster; neither workflow nor monitoring has been deployed to AWS.

## Security and release status

PR #3 run 50403739716 passed three application check jobs and nine image scans. The PostgreSQL and FHIR replacements both passed local smoke tests and Trivy with zero HIGH or CRITICAL findings. Reviewed delivery still depends on the branch-wide CI checks and AWS OIDC/SSM activation. Automatic application releases retain the deployed PostgreSQL image until a separate compatibility review. See the [Trivy remediation record](evidence/security/trivy-remediation.md). AI inference remains HTTP 501, complete admin MFA verification is pending, and Task 2.2 recorded seven moderate dependency advisories.

## Source Revisions

| Component | Main Commit |
|-----------|-------------|
| Backend | 671d003 |
| Web | 9b10f19 |
| Admin | bc840f4 |
| Mobile | b21fcbf |

## Data Policy

This project uses synthetic application data for academic demonstration.

## Repository Isolation

This repository is maintained independently of the original HealthDastaan FYP repositories.
