import { httpRequestsTotal, metricsRegistry, recordHttpRequest } from './metrics';

describe('backend Prometheus metrics', () => {
  beforeEach(() => httpRequestsTotal.reset());

  it('records bounded route-template labels without request values', async () => {
    recordHttpRequest('GET', '/v1/patients/:patientId/records', 200, 0.125);
    recordHttpRequest('CUSTOM-METHOD', 'https://example.invalid/path?token=hidden', 500, 0.5);

    const output = await metricsRegistry.metrics();
    expect(output).toContain(
      'hd_devops_http_requests_total{method="GET",route="/v1/patients/:patientId/records",status_code="200",service="backend"} 1',
    );
    expect(output).toContain('method="OTHER",route="unmatched",status_code="500"');
    expect(output).not.toContain('patient-identifier');
    expect(output).not.toContain('token=hidden');
  });
});
