# Architecture details for the Phase 2 submission

This is a text specification for preparing the submission architecture illustration separately. It describes the checked-in configuration and the previously verified deployments. The local Kind monitoring stack is separate from the public AWS K3s application.

## Components and responsibilities

| Component | Technology and responsibility | Runtime connection |
| --- | --- | --- |
| `hd-devops-web` | Next.js 16 and React 19 public and staff web UI; the server-side frontend calls the backend | HTTP to `hd-devops-backend:3000` inside the application network |
| `hd-devops-admin` | Next.js 16 and React 19 administration UI | HTTP to `hd-devops-backend:3000/v1` |
| `hd-devops-mobile` / Compose `hd-devops-mobile-web` | Flutter web build served by a web server; patient-facing demonstration | Browser calls the public `/v1` API origin |
| `hd-devops-backend` | NestJS 10 modular API, Prisma 6, JWT authorization, PHR and consent handling, FHIR and object-storage integration | HTTP `3000` in Kubernetes; private Prometheus `/metrics` on `9464` in the Kind monitoring profile |
| `hd-devops-ai` | Python 3.12 FastAPI service served by Uvicorn | Private HTTP `8000`; health route works, inference currently returns HTTP 501 |
| `hd-devops-postgres` | PostgreSQL 16 with pgvector, synthetic records and forced row-level security | Private TCP `5432`; `healthdastaan_app` has no superuser or `BYPASSRLS` privileges |
| `hd-devops-minio` | Private S3-compatible document objects in bucket `hd-devops-docs` | Private HTTP `9000` |
| `hd-devops-fhir` | HAPI FHIR R4 service, with a persistent H2 file in this evaluation stack | Private HTTP `8080/fhir`; only the backend should call it |
| Migration and MinIO initialization Jobs | Apply database migrations and seed synthetic data; initialize private object storage | Run before backend readiness; use separate credentials |

The API reference is [the catalogue](../src/backend/docs/03-api/API_CATALOGUE.md) and [OpenAPI JSON](../src/backend/docs/03-api/openapi.json). The public readiness path is `/v1/health/ready`. The API uses exact allowed browser origins; backend-to-database, MinIO, FHIR and AI traffic uses service DNS.

## Source, review and automated delivery

`feature/*` branches target `development`; reviewed promotion PRs target protected `main`. The verified main protection requires passing checks and independent approval. The GitHub Actions workflow `.github/workflows/cicd.yml` checks backend, web, admin and Flutter tests; builds eleven image targets; runs Trivy and blocks HIGH/CRITICAL findings; then, on a trusted `main` push, publishes private GHCR images named `ghcr.io/abdulrafay300/healthdastaan-devops-<component>` with both `sha-<full-commit-sha>` and `latest` tags. The eleven targets are backend, AI, web, admin, mobile web, PostgreSQL, migration, MinIO, MinIO initialization, FHIR and the local gateway. The gateway is for Compose; the K3s chart uses Traefik instead.

The protected `production` GitHub environment restricts the AWS deployment job to `main`. GitHub OIDC assumes `HDDevOpsGitHubDeploy` with the immutable repository and production-environment subject and `sts.amazonaws.com` audience. Its policy permits only the fixed `HDDevOpsDeployRelease` Systems Manager document on the project-tagged evaluation instance and scoped command-result reads in Singapore. The document runs the reviewed release script on the existing node. That script updates Helm with immutable SHA image tags, retains the live PostgreSQL image, waits for migration and workload rollouts, and requests rollback on failure. GitHub Actions then checks public HTTPS, readiness, version, RLS, frontend routes and availability samples. No long-lived AWS key or public Kubernetes API is used. [Release record](../evidence/phase-4/verification.md).

## Local container and Kubernetes layout

The root Compose project is `hd-devops`. Its eleven named containers/jobs include nine long-running services and the two initialization jobs. `hd-devops-gateway` binds only host loopback ports `4000` (API), `4001` (web), `4002` (admin), `4003` (Flutter web) and `3000` (Flutter development API alias). Compose uses separate `ingress`, `edge`, `data` and `integrations` networks; the latter three are internal. Named volumes retain PostgreSQL, MinIO and FHIR data. Independently generated secrets are mounted from ignored `.env.secrets/` files.

The dedicated Kind cluster `hd-devops` has one control-plane node and two workers. The `hd-devops` namespace contains five stateless Deployments (`backend`, `ai`, `web`, `admin`, `mobile`) at two replicas each; PostgreSQL, MinIO and FHIR are StatefulSets at one replica each. Their Services are ClusterIP. Backend, web and admin Services listen on `3000`; AI on `8000`; mobile and FHIR on `8080`; MinIO on `9000`; PostgreSQL on `5432`. Backend's metrics Service port `9464` is private. PostgreSQL, MinIO and FHIR claims are `5Gi`, `2Gi` and `2Gi`. A ConfigMap supplies non-secret origins and service URLs; Kubernetes Secrets hold generated credentials. Restricted service accounts, non-root security contexts, readiness/startup/liveness probes, requests/limits, NetworkPolicies and `maxUnavailable: 0` rolling Deployments limit access and support a single-node-compatible rollout. The three-node local cluster routes `localhost`, `admin.localhost` and `mobile.localhost` through Traefik on loopback HTTP port `8088`.

## AWS evaluation layout and public request flow

The existing CloudFormation stack `hd-devops-k3s` is in `ap-southeast-1`: a dedicated `10.84.0.0/16` VPC, `10.84.1.0/24` public subnet, internet gateway and route table, security group, launch template and one Ubuntu 24.04 `m7i-flex.large` EC2 node with an encrypted 40 GiB gp3 root volume. The security group allows public TCP `80` for certificate challenges and redirect and TCP `443` for HTTPS; management uses Systems Manager. The node has an EC2 instance profile, K3s v1.34.11+k3s1 and Helm v4.3.3. K3s secrets encryption is enabled; the Kubernetes API, SSH, databases and internal Services have no public listener in the template. This is a single-node evaluation deployment, not failure-tolerant production hosting.

Public DNS uses the node-IP-based `13-229-235-189.sslip.io` name and `admin.` and `mobile.` subdomains. A browser reaches Traefik over HTTPS `443`; cert-manager maintains the Let's Encrypt certificate. Traefik sends the apex `/v1` prefix to backend `3000` and `/` to web `3000`, the admin host to admin `3000`, and the mobile host to mobile `8080`. HTTP `80` redirects to HTTPS. Web and admin server calls reach the private backend Service. Backend calls PostgreSQL `5432`, MinIO `9000`, FHIR `8080/fhir` and AI `8000` over cluster networking. NetworkPolicies admit only intended source workloads. Generated Kubernetes Secrets and private GHCR pull credentials are separate from the repository; synthetic data is used. The K3s profile pulls commit-tagged GHCR images with `IfNotPresent` and uses `local-path` PVCs. [AWS operations](aws-k3s.md).

## Metrics, logs and alerts

Monitoring runs **only in the separate local Kind `monitoring` namespace**. `kube-prometheus-stack` provides Prometheus, Grafana, Prometheus Operator, kube-state-metrics and Node Exporter; Alloy discovers labeled application pods through the Kubernetes API and sends their logs to private Loki's `/loki/api/v1/push`. The application ServiceMonitor scrapes both backend replicas at `/metrics` on TCP `9464` every 15 seconds. Node Exporter supplies node CPU/memory; Kubernetes/cAdvisor and kube-state-metrics supply pod resources, readiness and restart series. Grafana queries Prometheus for request rate, P95/P99, 5xx count/ratio, node/pod CPU and memory, and availability, and Loki for searchable application logs. The [dashboard JSON](../monitoring/prometheus/dashboard.json) is exported in the repository.

`HealthDastaanBackendHigh5xxRate` is a PrometheusRule: 5xx ratio above 5% for two minutes, guarded by more than three requests per minute. A retained synthetic `promtool` Job proved normal, pending, firing and resolved states; the healthy live rule remained inactive. No external Alertmanager notification or AWS monitoring deployment is claimed. Grafana and Loki are ClusterIP only; Grafana is reached through an authenticated local port-forward. The backend metrics port is absent from public ingress and allowed only from Prometheus by NetworkPolicy. [Task 2.6 evidence](../evidence/phase-5/verification.md).

## Distinctions to show in a separate illustration

- Compose and Kind are isolated local evaluation environments; Compose publishes loopback ports, while Kind has three nodes and loopback HTTP ingress.
- AWS K3s uses one EC2 node, public HTTPS with cert-manager, private GHCR pulls and local-path PVCs. Its application is automatically updated after a protected-main merge.
- Prometheus, Grafana, Loki and Alloy currently run in Kind, **not** on AWS. Do not draw a live AWS metrics or log edge that has not been deployed.
- GHCR publishing and OIDC/SSM deployment are GitHub Actions flows; patient requests never pass through GHCR, OIDC or SSM.
