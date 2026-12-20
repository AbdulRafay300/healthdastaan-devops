# Kubernetes manifests

This folder contains the cluster-level configuration:

| File | Purpose |
| --- | --- |
| `namespace.yaml` | The `hd-devops` namespace with the restricted Pod Security Standard |
| `cluster/kind.yaml` | The local three-node Kind cluster (one control plane, two workers) |
| `cluster/traefik-values.yaml` | Traefik ingress controller values for the Kind cluster |

The application workloads are defined as a reusable Helm chart in [`../charts/healthdastaan`](../charts/healthdastaan). The same chart is used for the local Kind cluster and the AWS K3s evaluation node.

| Template | Kubernetes objects |
| --- | --- |
| [`stateless.yaml`](../charts/healthdastaan/templates/stateless.yaml) | Deployments and ClusterIP Services for the backend, AI service, web, admin and Flutter web, with replicas, liveness, readiness and startup probes |
| [`postgres.yaml`](../charts/healthdastaan/templates/postgres.yaml), [`minio.yaml`](../charts/healthdastaan/templates/minio.yaml), [`fhir.yaml`](../charts/healthdastaan/templates/fhir.yaml) | StatefulSets, Services and persistent volume claims |
| [`configmap.yaml`](../charts/healthdastaan/templates/configmap.yaml) | Non-secret application configuration |
| [`ingress.yaml`](../charts/healthdastaan/templates/ingress.yaml) | Public host and path routing |
| [`jobs.yaml`](../charts/healthdastaan/templates/jobs.yaml) | Database migration, synthetic seed and bucket initialization Jobs |
| [`network-policies.yaml`](../charts/healthdastaan/templates/network-policies.yaml), [`resource-quota.yaml`](../charts/healthdastaan/templates/resource-quota.yaml), [`service-account.yaml`](../charts/healthdastaan/templates/service-account.yaml) | Network isolation, resource limits and service accounts |

Secrets are generated outside the repository and referenced by name; no secret values are committed. See the [Kubernetes deployment guide](../docs/kubernetes.md).
