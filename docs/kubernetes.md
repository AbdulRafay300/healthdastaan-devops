# Local Kubernetes deployment

Last verified: 2026-12-17. This profile runs a synthetic-data demonstration in its own Kind cluster, `hd-devops`. It is independent of the original FYP environments and does not stop the separate Compose stack.

## Prerequisites and deployment

Use Windows PowerShell 5.1, Docker Desktop with Linux containers, Kind, kubectl, Helm 3, and the repository's local `.env.secrets` created by `scripts/Initialize-DevOpsSecrets.ps1`. The script creates random credentials; never copy credentials from another environment. The cluster uses the pinned Kind node image in `k8s/cluster/kind.yaml`, one control plane and two workers. Traefik chart 43.3.0 is installed in its own `traefik` namespace.

```powershell
.\scripts\Initialize-DevOpsSecrets.ps1
.\scripts\Deploy-Kind.ps1
kubectl config current-context
kubectl -n hd-devops get deploy,sts,job,pods,pvc
```

The deploy script checks whether the named cluster exists, applies generated Kubernetes Secret objects without printing values, checks each node's local image tags, and loads only missing images. It then installs the pinned Traefik chart and the local Helm chart. The chart's migration and private MinIO bucket initialization Jobs run before the backend becomes ready. Application service accounts do not mount tokens and have no Kubernetes RoleBindings.

## Local endpoints

The Kind node binds only to host loopback port 8088. The Docker Compose services retain their separate ports.

| Component | URL |
| --- | --- |
| Web portal | http://localhost:8088 |
| Backend readiness | http://localhost:8088/v1/health/ready |
| Admin portal | http://admin.localhost:8088 |
| Flutter web demo | http://mobile.localhost:8088 |

PostgreSQL, MinIO, FHIR and AI have only ClusterIP services. PostgreSQL, MinIO and FHIR use retained PVCs (5 GiB, 2 GiB, 2 GiB). Do not remove PVCs as part of normal redeployment. Ingress uses local HTTP only and is not a production TLS configuration.

## Verification

```powershell
.\scripts\Verify-Kind.ps1
.\scripts\Verify-Kind-Persistence.ps1
.\scripts\Verify-Kind-Rollout.ps1
```

The verification scripts are scoped to context `kind-hd-devops` and namespace `hd-devops`. They validate ingress, exact-origin CORS, synthetic sign-in, admin MFA challenge, patient PHR authorization, private storage upload/download, cross-patient denial, pod recovery, PVC-backed persistence, and Helm rolling upgrade/rollback with an external readiness probe. The persistence script deletes only project pods so their controllers recreate them; it does not delete PVCs or data. The rollout verifier writes a timestamped CSV and refuses to overwrite existing evidence.

See [the executed evidence report](../evidence/phase-2-task-2.3.md). The current successful rollout evidence is [phase-2-task-2.3-rollout-confirmed.csv](../evidence/phase-2-task-2.3-rollout-confirmed.csv).

## Chart profiles and image tags

`charts/healthdastaan` contains the reusable workloads, services, probes, resource policy, NetworkPolicies, ingress, initialization Jobs, and PVC definitions. `values.yaml` is the Kind profile and uses preloaded local images with `imagePullPolicy: Never`. `values-k3s.yaml` is a future configuration template using immutable commit-SHA image tag placeholders and `IfNotPresent`; it is not a deployed or production-ready K3s profile. Build the web and Flutter images with public local endpoints baked into their frontend bundles; do not pass credentials as build arguments.

Future registry names follow `ghcr.io/abdulrafay300/healthdastaan-devops-<component>:sha-<full-commit-sha>`. GHCR publishing is pending Task 2.4. Supply a trusted registry, immutable tags, a managed StorageClass and TLS/hostname settings before any K3s deployment.

## Security and known limits

The namespace enforces the restricted Pod Security Admission profile. Application containers run non-root with seccomp, drop Linux capabilities, and set resource requests/limits and probes. NetworkPolicies limit ingress and egress; a direct AI-to-PostgreSQL probe timed out while backend readiness confirmed its permitted database path. Database migration uses a separate role; application and migration roles are neither superusers nor `BYPASSRLS`. PostgreSQL has pgvector and pgcrypto enabled, and RLS remains forced on protected tables.

Only generated local credentials and synthetic application records are used. `.env.secrets/` is ignored and not stored in images or manifests; manifests contain only Secret references. This local demo has no TLS, AWS resources, GHCR automation, Kubernetes CI/CD, or monitoring. AI inference still returns HTTP 501; admin full TOTP enrollment/verification is incomplete; seven moderate dependency advisories remain as documented in the Task 2.2 evidence. Flutter web is a local/staging demonstration only and not for live patient care.
