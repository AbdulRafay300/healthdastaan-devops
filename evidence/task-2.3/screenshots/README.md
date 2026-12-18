# Task 2.3 screenshots

Captured 2026-12-17 from the running local `kind-hd-devops` cluster and application. Kubernetes tables are rendered from current `kubectl` JSON output; the application image is a headless browser capture of the live local web route. No secrets, login forms, tokens, or synthetic patient records are displayed.

| File | Contents |
| --- | --- |
| [kubernetes-nodes-and-workloads.png](kubernetes-nodes-and-workloads.png) | Ready Kind nodes, Deployments, StatefulSets, and completed setup Jobs. |
| [kubernetes-services-ingress-pvcs.png](kubernetes-services-ingress-pvcs.png) | ClusterIP services, Traefik routes, and bound persistent volume claims. |
| [running-web-application.png](running-web-application.png) | Public landing page served by the local web application through Traefik. |
| [kubectl-snapshot.txt](kubectl-snapshot.txt) | Sanitized output for the context, nodes, workload/pod/PVC status, services and ingress commands used for the cluster screenshots. |
