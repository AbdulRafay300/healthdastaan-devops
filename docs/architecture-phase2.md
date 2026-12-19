# Phase-2 architecture source

```mermaid
flowchart LR
  Browser[Public browser] -->|HTTPS 443| T[Traefik and cert-manager]
  T --> Web[Web and patient portal]
  T --> Admin[Admin portal]
  T --> Mobile[Flutter web]
  T --> API[Backend API]
  Web -->|ClusterIP| API
  Admin -->|ClusterIP| API
  API --> DB[(PostgreSQL 16 and pgvector)]
  API --> S3[(MinIO)]
  API --> FHIR[FHIR service]
  API --> AI[AI API; inference HTTP 501]
  API -. private port 9464 .-> Prom[Prometheus]
  Pods -. Kubernetes API logs .-> Alloy[Grafana Alloy]
  Prom --> Grafana[Grafana; ClusterIP and port-forward only]
  Alloy --> Loki[(Loki; private, 24h retention)]
  Grafana --> Loki
  PR[Pull request] --> CI[GitHub Actions lint, test, build and Trivy]
  CI --> Main[Independently reviewed merge into protected main]
  Main --> Publish[Main workflow builds, scans and publishes]
  Publish --> GHCR[Private GHCR SHA and latest tags]
  Publish --> OIDC[GitHub production environment and AWS OIDC role]
  OIDC --> SSM[Fixed SSM deployment document]
  GHCR --> K3s[Existing K3s evaluation node]
  SSM --> K3s
```

The public ingress serves the existing single-node K3s evaluation application. Prometheus, Grafana, Loki, and Alloy run in the separate Kind cluster. Two application replicas support a rolling update within the K3s node. See the [release record](../evidence/phase-4/verification.md) and [screenshot index](../evidence/README.md) for measured results.
