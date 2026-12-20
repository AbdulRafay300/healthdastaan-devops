# Local Kubernetes deployment

Last verified: 2026-12-19. This profile runs a synthetic-data demonstration in its own Kind cluster, `hd-devops`. It is independent of the original FYP environments and does not stop the separate Compose stack.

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

## Component responsibilities

The Helm chart separates stateless application Deployments from the PostgreSQL, MinIO and FHIR StatefulSets. ClusterIP Services provide in-cluster discovery, while Ingress routes the documented local hosts. Readiness and startup probes control rollout availability; liveness probes restart unhealthy containers. PVCs retain state across pod recreation and must not be deleted during routine redeployment.

## Verification

```powershell
.\scripts\Verify-Kind.ps1
.\scripts\Verify-Kind-Persistence.ps1
.\scripts\Verify-Kind-Rollout.ps1
```

The verification scripts are scoped to context `kind-hd-devops` and namespace `hd-devops`. They validate ingress, exact-origin CORS, synthetic sign-in, admin MFA challenge, patient PHR authorization, private storage upload/download, cross-patient denial, pod recovery, PVC-backed persistence, and Helm rolling upgrade/rollback with an external readiness probe. The persistence script deletes only project pods so their controllers recreate them; it does not delete PVCs or data. The rollout verifier writes a timestamped CSV and refuses to overwrite existing evidence.

See [the executed evidence report](../evidence/phase-2-task-2.3.md). The current successful rollout evidence is [phase-2-task-2.3-rollout-confirmed.csv](../evidence/phase-2-task-2.3-rollout-confirmed.csv).

The isolated monitoring profile is installed separately in namespace `monitoring`; it uses private ClusterIP Services and a local port-forward only. See [Local observability](monitoring.md) and its [verified targets, dashboard, Loki and alert evidence](../evidence/phase-5/verification.md).

For a quick readiness check, use `kubectl -n hd-devops get pods` and `kubectl -n hd-devops rollout status deployment/<name>`. If a pod is not ready, inspect `kubectl -n hd-devops describe pod <pod>` and its logs. `ImagePullBackOff` usually means the image tag is not loaded in Kind or the K3s pull secret/tag is wrong; verify the profile's image settings. For Service or Ingress failures, check `kubectl -n hd-devops get svc,endpoints,ingress` and test the documented readiness URL.

These commands and the `kind-hd-devops` context apply only to local Kind. AWS K3s uses `values-k3s.yaml`, immutable registry tags and the separate [AWS K3s guide](aws-k3s.md); do not apply Kind image-loading or loopback assumptions there.

## Chart profiles and image tags

`charts/healthdastaan` contains the reusable workloads, services, probes, resource policy, NetworkPolicies, ingress, initialization Jobs, and PVC definitions. `values.yaml` is the Kind profile and uses preloaded local images with `imagePullPolicy: Never`. `values-k3s.yaml` is the K3s profile used by the verified evaluation deployment and uses immutable commit-SHA tag inputs with `IfNotPresent`; this is a single-node evaluation stack, not a production HA design. The reviewed release script retains the existing PostgreSQL image. Build web/mobile images with the intended public HTTPS API origin and never pass credentials as build arguments.

Registry names follow `ghcr.io/abdulrafay300/healthdastaan-devops-<component>:sha-<full-commit-sha>`. The [successful main release](https://github.com/AbdulRafay300/healthdastaan-devops/actions/runs/50427287054) published all eleven image tag pairs and deployed through the fixed SSM release document. The live evaluation endpoints use HTTPS; the separate Kind profile remains loopback HTTP.

## Security and known limits

The namespace enforces the restricted Pod Security Admission profile. Application containers run non-root with seccomp, drop Linux capabilities, and set resource requests/limits and probes. NetworkPolicies limit ingress and egress; a direct AI-to-PostgreSQL probe timed out while backend readiness confirmed its permitted database path. Database migration uses a separate role; application and migration roles are neither superusers nor `BYPASSRLS`. PostgreSQL has pgvector and pgcrypto enabled, and RLS remains forced on protected tables.

Only generated local credentials and synthetic application records are used. `.env.secrets/` is ignored and not stored in images or manifests; manifests contain only Secret references. This Kind profile has no public TLS. Its observability stack is verified only in local Kind; the automatic CI/CD release targets existing AWS K3s without installing monitoring there. AI inference still returns HTTP 501; admin full TOTP enrollment/verification is incomplete; seven moderate dependency advisories remain as documented in the Task 2.2 evidence. Flutter web is an evaluation demonstration only and not for live patient care.
