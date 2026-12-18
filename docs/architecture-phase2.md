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
  PR[Reviewed pull request] --> CI[GitHub-hosted CI, tests, Docker build, Trivy]
  CI --> GHCR[Private GHCR SHA and latest tags]
  Main[Reviewed main merge] --> OIDC[GitHub OIDC role]
  OIDC --> SSM[Fixed SSM deployment document]
  GHCR --> K3s[Existing K3s evaluation node]
  SSM --> K3s
```

The diagram describes the intended workflow and current code wiring. CI, OIDC and monitoring are not yet live; see the [rubric tracker](phase-2-rubric-tracker.md) for actual executed evidence and blockers. The K3s host is a single node; two application replicas do not provide node-level high availability.
