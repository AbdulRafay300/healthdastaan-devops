# DevOps telemetry verification — 2026-12-19

## Scope

This report covers the imported backend source copy inside `healthdastaan-devops` only. It adds a private Prometheus listener for the isolated local Kind monitoring profile. No clinical API route, schema, migration, or canonical FYP requirement changed. No original FYP repository or production service was accessed.

## Results

| Check | Result | Evidence |
| --- | --- | --- |
| `metrics.spec.ts` and `env.validation.spec.ts` targeted unit suites | PASS — 8 tests | Executed for the `METRICS_PORT` default/range and bounded request metrics. |
| Nest backend build | PASS | Executed after the runtime environment configuration change. |
| Focused ESLint on changed backend TypeScript files | PASS | No findings in the metrics listener, startup wiring or environment validation. |
| Helm lint and local chart render | PASS | Includes private port 9464 and the backend metrics Service port. |
| Kind runtime endpoint | PASS — HTTP 200 | Private `/metrics` returned the request counter and duration histogram families. |
| Prometheus target health | PASS — 2/2 backend replicas `up` | The local metrics NetworkPolicy restricts scrape ingress to the Prometheus workload in `monitoring`. |
| Readiness and RLS | PASS | DB/HAPI ready, enforced RLS, non-superuser application role and `BYPASSRLS=false`; sanitized details in [DevOps runtime evidence](../../../../../evidence/phase-5/verification.md). |

The full backend regression suite was not rerun for this telemetry-only change. Existing isolated application, persistence, Docker and Kind verification remains recorded in the DevOps evidence reports. The local Prometheus rule lifecycle was separately tested with synthetic counters by a non-root `promtool` Job; the live rule remains inactive under normal traffic.
