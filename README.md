# HealthDastaan DevOps

DevOps Phase-2 MVP Project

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

## AWS K3s evaluation preparation

An optional isolated AWS K3s deployment package is prepared but has not been provisioned. It uses an explicit approval gate, synthetic credentials, private GHCR images and a user-owned HTTPS domain. See [AWS K3s preparation](docs/aws-k3s.md) for CloudShell-only preflight and deployment steps, IAM review, cost estimates and teardown. The AWS evidence register is under [evidence/task-2.3/aws](evidence/task-2.3/aws/README.md). Do not retry the expired local AWS CLI session; use CloudShell for approved manual AWS commands.

## Local Kubernetes deployment

Task 2.3 uses a dedicated Kind cluster and the reusable Helm chart. It does not replace or stop the Docker Compose stack. See the [Kubernetes deployment guide](docs/kubernetes.md) for prerequisites, secret handling, URLs, verification commands, and current limitations. Run `.\scripts\Deploy-Kind.ps1` to create or update only the `hd-devops` Kind cluster.

## Planned DevOps Stack

- Docker and Docker Compose
- Kubernetes (Kind; AWS K3s preparation only, not deployed)
- Helm
- GitHub Actions
- GitHub Container Registry
- Prometheus and Grafana
- Loki and Grafana Alloy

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
