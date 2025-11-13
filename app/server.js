const express = require('express');
const client = require('prom-client');

const app = express();
const PORT = 8080;

const register = new client.Registry();

client.collectDefaultMetrics({ register });

const httpRequestDuration = new client.Histogram({
  name: 'http_request_duration_seconds',
  help: 'Duration of HTTP requests in seconds',
  labelNames: ['method', 'route', 'status_code'],
  buckets: [0.1, 0.5, 1, 2, 5]
});

const httpRequestCounter = new client.Counter({
  name: 'http_requests_total',
  help: 'Total number of HTTP requests',
  labelNames: ['method', 'route', 'status_code']
});

const cpuUsageGauge = new client.Gauge({
  name: 'app_cpu_usage_percent',
  help: 'Simulated CPU usage percentage'
});

const memoryUsageGauge = new client.Gauge({
  name: 'app_memory_usage_bytes',
  help: 'Simulated memory usage in bytes'
});

register.registerMetric(httpRequestDuration);
register.registerMetric(httpRequestCounter);
register.registerMetric(cpuUsageGauge);
register.registerMetric(memoryUsageGauge);

app.use((req, res, next) => {
  const start = Date.now();
  
  res.on('finish', () => {
    const duration = (Date.now() - start) / 1000;
    httpRequestDuration.labels(req.method, req.route?.path || req.path, res.statusCode).observe(duration);
    httpRequestCounter.labels(req.method, req.route?.path || req.path, res.statusCode).inc();
  });
  
  next();
});

setInterval(() => {
  const cpuUsage = Math.random() * 100;
  const memoryUsage = 500000000 + Math.random() * 500000000;
  
  cpuUsageGauge.set(cpuUsage);
  memoryUsageGauge.set(memoryUsage);
}, 5000);

app.get('/', (req, res) => {
  res.json({
    status: 'healthy',
    message: 'Demo app is running',
    timestamp: new Date().toISOString()
  });
});

app.get('/metrics', async (req, res) => {
  res.setHeader('Content-Type', register.contentType);
  const metrics = await register.metrics();
  res.send(metrics);
});

app.get('/health', (req, res) => {
  res.json({ status: 'UP' });
});

app.get('/stress', (req, res) => {
  cpuUsageGauge.set(85);
  res.json({ message: 'CPU stress simulated' });
});

app.listen(PORT, '0.0.0.0', () => {
  console.log(`Server running on port ${PORT}`);
});
