// Lightweight Zero-Dependency CORS Reverse Proxy for Flutter Web Development
// Bridges Chrome at http://localhost:8080 with https://api.healthdastaan.com

const http = require('http');
const https = require('https');

const TARGET_HOST = 'api.healthdastaan.com';
const PORT = 3000;

const server = http.createServer((req, res) => {
  // Set open CORS headers for local Flutter Web development
  res.setHeader('Access-Control-Allow-Origin', '*');
  res.setHeader('Access-Control-Allow-Methods', 'GET, POST, PUT, DELETE, OPTIONS, PATCH');
  res.setHeader('Access-Control-Allow-Headers', 'Content-Type, Authorization, X-Request-Id, Accept');
  res.setHeader('Access-Control-Allow-Credentials', 'true');

  if (req.method === 'OPTIONS') {
    res.writeHead(204);
    res.end();
    return;
  }

  const options = {
    hostname: TARGET_HOST,
    port: 443,
    path: req.url,
    method: req.method,
    headers: {
      ...req.headers,
      host: TARGET_HOST,
      origin: `https://${TARGET_HOST}`,
    },
  };

  const proxyReq = https.request(options, (proxyRes) => {
    // Forward status code
    res.statusCode = proxyRes.statusCode;

    // Forward response headers while preserving CORS
    for (const [key, value] of Object.entries(proxyRes.headers)) {
      if (!key.toLowerCase().startsWith('access-control-')) {
        res.setHeader(key, value);
      }
    }
    res.setHeader('Access-Control-Allow-Origin', '*');

    proxyRes.pipe(res);
  });

  proxyReq.on('error', (err) => {
    console.error('[Proxy Error]', err.message);
    if (!res.headersSent) {
      res.writeHead(502, { 'Content-Type': 'application/json' });
      res.end(JSON.stringify({
        statusCode: 502,
        errorCode: 'BAD_GATEWAY',
        message: `Proxy failed to connect to https://${TARGET_HOST}: ${err.message}`,
      }));
    }
  });

  req.pipe(proxyReq);
});

server.listen(PORT, 'localhost', () => {
  console.log(`[HealthDastaan CORS Proxy] Running on http://localhost:${PORT} -> https://${TARGET_HOST}`);
});
