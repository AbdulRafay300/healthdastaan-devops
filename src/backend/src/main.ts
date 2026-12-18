import { NestFactory } from '@nestjs/core';
import { NestExpressApplication } from '@nestjs/platform-express';
import { ConfigService } from '@nestjs/config';
import type { NextFunction, Request, Response } from 'express';
import { Logger } from 'nestjs-pino';
import { join } from 'path';
import { createServer } from 'http';
import { AppModule } from './app.module';
import { configureHttpSecurity } from './config/http-security';
import { metricsRegistry, recordHttpRequest } from './observability/metrics';

async function bootstrap() {
  const app = await NestFactory.create<NestExpressApplication>(AppModule, {
    bufferLogs: true,
    rawBody: true,
  });

  // Attach nestjs-pino structured logger
  const pinoLogger = app.get(Logger);
  app.useLogger(pinoLogger);

  const configService = app.get(ConfigService);
  const port = configService.get<number>('app.port', 3000);
  app.use((request: Request, response: Response, next: NextFunction) => {
    const startedAt = process.hrtime.bigint();
    response.once('finish', () => {
      // Use the registered route template, never the raw URL or query string.
      const route = request.route?.path ? `${request.baseUrl}${request.route.path}` : 'unmatched';
      recordHttpRequest(
        request.method,
        route,
        response.statusCode,
        Number(process.hrtime.bigint() - startedAt) / 1_000_000_000,
      );
    });
    next();
  });
  configureHttpSecurity(app, configService);
  app.useStaticAssets(join(process.cwd(), 'public'), {
    prefix: '/public/',
    setHeaders: (res) => res.setHeader('Cross-Origin-Resource-Policy', 'cross-origin'),
  });

  await app.listen(port);
  const metricsPort = configService.get<number>('app.metricsPort', 9464);
  const metricsServer = createServer(async (request, response) => {
    if (request.method !== 'GET' || request.url !== '/metrics') {
      response.writeHead(404).end();
      return;
    }

    response.writeHead(200, { 'Content-Type': metricsRegistry.contentType });
    response.end(await metricsRegistry.metrics());
  });
  metricsServer.listen(metricsPort, '0.0.0.0');
  metricsServer.on('error', (error) =>
    pinoLogger.error(error, 'Prometheus metrics listener failed'),
  );
  pinoLogger.log(`HealthDastaan backend running on port ${port} with prefix /v1`);
}

bootstrap();
