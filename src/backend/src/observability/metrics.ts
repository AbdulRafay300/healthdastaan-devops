import { Counter, Histogram, Registry, collectDefaultMetrics } from '@prometheus-io/client';

export const metricsRegistry = new Registry();
metricsRegistry.setDefaultLabels({ service: 'backend' });
collectDefaultMetrics({ register: metricsRegistry, prefix: 'hd_devops_' });

export const httpRequestsTotal = new Counter({
  name: 'hd_devops_http_requests_total',
  help: 'HTTP requests completed by the backend.',
  labelNames: ['method', 'route', 'status_code'] as const,
  registers: [metricsRegistry],
});

export const httpRequestDuration = new Histogram({
  name: 'hd_devops_http_request_duration_seconds',
  help: 'Backend HTTP request duration in seconds.',
  labelNames: ['method', 'route', 'status_code'] as const,
  buckets: [0.005, 0.01, 0.025, 0.05, 0.1, 0.25, 0.5, 1, 2.5, 5],
  registers: [metricsRegistry],
});

const allowedMethods = new Set(['GET', 'POST', 'PUT', 'PATCH', 'DELETE', 'HEAD', 'OPTIONS']);

export function recordHttpRequest(
  method: string,
  route: string,
  statusCode: number,
  durationSeconds: number,
): void {
  const labels = {
    method: allowedMethods.has(method) ? method : 'OTHER',
    route: route.startsWith('/') ? route : 'unmatched',
    status_code: String(statusCode),
  };
  httpRequestsTotal.inc(labels);
  httpRequestDuration.observe(labels, durationSeconds);
}
