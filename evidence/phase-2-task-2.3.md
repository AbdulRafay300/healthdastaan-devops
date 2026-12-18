# Phase 2 Task 2.3: Kubernetes local orchestration evidence

Executed 2026-12-17 on `feature/kubernetes-orchestration` in `C:\DevOps\healthdastaan-devops`. Cluster context: `kind-hd-devops`. No original FYP repository or runtime was accessed. The existing `hd-devops` Compose stack was left running and unchanged. See [deployment instructions](../docs/kubernetes.md), the [Phase 2 register](../docs/phase-2.md), and [sanitized cluster and application screenshots](task-2.3/screenshots/README.md).

## Cluster and release

Commands executed:

```powershell
.\scripts\Deploy-Kind.ps1
kubectl get nodes -o wide
kubectl -n hd-devops get deploy,sts,job,pods,pvc -o wide
```

PASS: Dedicated Kind cluster `hd-devops`, Kubernetes v1.34.11, has one Ready control plane and two Ready workers. Host ingress binds to loopback port 8088 through Traefik. The final idempotent deploy-script run exited 0; it observed the existing cluster and preloaded images and completed Helm release upgrades (Traefik revision 3, application revision 8), with migration and init Jobs already completed.

| Resource | Ready / result |
| --- | --- |
| `hd-devops-backend` Deployment | 2/2 |
| `hd-devops-ai` Deployment | 2/2 |
| `hd-devops-web` Deployment | 2/2 |
| `hd-devops-admin` Deployment | 2/2 |
| `hd-devops-mobile` Deployment | 2/2 |
| `hd-devops-postgres` StatefulSet | 1/1 |
| `hd-devops-minio` StatefulSet | 1/1 |
| `hd-devops-fhir` StatefulSet | 1/1 |
| `hd-devops-db-migrate-1-0-0` Job | Complete 1/1 |
| `hd-devops-minio-init-1-0-0-r2` Job | Complete 1/1 |
| `data-hd-devops-postgres-0` PVC | Bound, 5 GiB |
| `data-hd-devops-minio-0` PVC | Bound, 2 GiB |
| `data-hd-devops-fhir-0` PVC | Bound, 2 GiB |

Traefik runs two replicas. Every application Deployment had two Ready replicas; all stateful pods and PVCs were ready/bound at evidence capture.

## Images and resource budget

The 10 images already built for Task 2.2 were reused and loaded to each Kind node. Only the Admin and Flutter web images had been specially built for the Kind ingress configuration; there was no wholesale rebuild in the deployment script. Local Docker image sizes (`docker image ls`):

| Image | Size |
| --- | ---: |
| backend | 510 MB |
| AI | 290 MB |
| web | 337 MB |
| admin (`kind-1.0.0`) | 342 MB |
| mobile web (`kind-1.0.0`) | 145 MB |
| PostgreSQL 16 + pgvector | 679 MB |
| migration | 661 MB |
| MinIO | 238 MB |
| MinIO init | 86 MB |
| FHIR | 1.04 GB |

Namespace quota usage: requests CPU 1850m/6 cores, requests memory 2688 MiB/8 GiB, limits CPU 7500m/12 cores, limits memory 7040 MiB/12 GiB, PVCs 3/6 and requested storage 9/14 GiB. Docker's Kind node container memory at capture: control plane 1.187 GiB, worker 2.026 GiB, worker2 1.157 GiB. These are node container readings; no metrics-server was installed and no per-pod live usage is claimed.

## Application and data checks

`scripts/Verify-Kind.ps1` exited 0 and reported:

- PASS: Traefik routed API, web, admin and Flutter assets; readiness and status routes responded.
- PASS: exact Flutter-origin CORS allowed and unrelated origin denied.
- PASS: generated synthetic staff authentication returned Secure, HttpOnly session cookie; admin returned the secure MFA challenge.
- PASS: two synthetic patient sign-ins, authenticated own PHR/timeline, unauthenticated denial, private MinIO upload/download byte match, and cross-patient document denial.
- PASS: backend health reported PostgreSQL and AI connectivity.

Database inspection in the isolated PostgreSQL instance confirmed pgvector/pgcrypto, 28 applied Prisma migrations, 44 FORCE-RLS tables, four synthetic accounts, and separate `healthdastaan_app` and `hd_devops_migrate` roles with neither superuser nor `BYPASSRLS`. Backend logs confirmed its database connection and restricted API role. A socket probe from an AI pod to PostgreSQL timed out (denied); backend readiness verified the intended allowed path.

`scripts/Verify-Kind-Persistence.ps1` exited 0. It recreated only one Flutter Deployment pod, PostgreSQL StatefulSet pod, and MinIO StatefulSet pod. Controllers restored two mobile replicas and one ready replica for each database/storage service. PostgreSQL and MinIO pod UIDs changed while PVC names remained the same; the synthetic document bytes were read back unchanged after each stateful pod recreation. No volumes were deleted.

`scripts/Verify-Kind-Rollout.ps1` exited 0: Helm changed the app version from 1.0.0 to 1.0.1, all five two-replica Deployments rolled, then Helm rolled back to 1.0.0. The outside-cluster readiness poll recorded 45 HTTP 200 samples and zero failures. Raw samples are in [phase-2-task-2.3-rollout-confirmed.csv](phase-2-task-2.3-rollout-confirmed.csv). An earlier partial monitor CSV is retained separately and is not used as the passing result.

The Flutter config test ran with dev defines and staging defines. Dev accepted `http://localhost:8088/v1`; staging rejected the same insecure URL. Results: two focused cases passed across the two invocations. The existing mobile regression suite had already passed 204 tests after the config change; it was not repeated for this task.

## Security, endpoints, and limitations

The namespace is labeled for Pod Security `restricted`. Workloads use non-root UIDs, seccomp, dropped capabilities, readiness/startup/liveness probes, resource requests and limits, and tokenless service accounts. Application services are ClusterIP; only Traefik has host ingress. Kubernetes Secrets were created from ignored `.env.secrets/` files and applied without printing values. Secret files are Git-ignored; no credentials are included in the chart. Network policy isolation was confirmed by the blocked AI-to-PostgreSQL probe.

URLs: web `http://localhost:8088`, backend readiness `http://localhost:8088/v1/health/ready`, admin `http://admin.localhost:8088`, Flutter demo `http://mobile.localhost:8088`.

Known limitations retained from Task 2.2: AI inference HTTP 501, incomplete admin TOTP enrollment/full MFA verification, and seven moderate dependency advisories. Automatic GHCR publishing remains pending Task 2.4. The K3s values file is a template only; no AWS/K3s deployment, public TLS endpoint, CI/CD, or monitoring was implemented. Local first-run issues were corrected during deployment: incompatible Kind image tag, duplicate Traefik temp volume, missing Prisma pooled URL in the migration readiness gate, and insufficient memory for the first MinIO init attempt. Current pinned cluster image, final Helm release, and revised 512 MiB init Job succeeded. No original FYP resources were stopped or modified.
