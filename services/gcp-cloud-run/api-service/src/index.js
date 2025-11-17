const express = require('express');
const cors = require('cors');
const helmet = require('helmet');
const { Logging } = require('@google-cloud/logging');
require('dotenv').config();

// Initialize Google Cloud Logging
const logging = new Logging();
const log = logging.log('cloudweaver-api');

// Initialize Express app
const app = express();

// Middleware
app.use(helmet());
app.use(cors());
app.use(express.json());
app.use(express.urlencoded({ extended: true }));

// Request logger middleware
app.use((req, res, next) => {
  const entry = log.entry({ severity: 'INFO' }, `${req.method} ${req.path}`);
  log.write(entry);
  next();
});

// Health check endpoint
app.get('/health', (req, res) => {
  res.status(200).json({
    status: 'healthy',
    timestamp: new Date().toISOString(),
    environment: process.env.ENVIRONMENT || 'unknown'
  });
});

// Ready check endpoint
app.get('/', (req, res) => {
  res.status(200).send('OK');
});

// API Routes
app.get('/api/v1/status', (req, res) => {
  res.status(200).json({
    service: 'cloudweaver-gcp-cloud-run',
    version: '1.0.0',
    uptime: process.uptime(),
    timestamp: new Date().toISOString()
  });
});

// Example endpoint
app.post('/api/v1/process', async (req, res) => {
  try {
    const { data } = req.body;
    
    if (!data) {
      return res.status(400).json({ error: 'Missing data in request' });
    }
    
    const entry = log.entry({ severity: 'INFO' }, `Processing data: ${JSON.stringify(data)}`);
    log.write(entry);
    
    res.status(200).json({
      status: 'processed',
      data: data,
      timestamp: new Date().toISOString()
    });
  } catch (error) {
    const entry = log.entry({ severity: 'ERROR' }, error.message);
    log.write(entry);
    
    res.status(500).json({
      error: 'Internal server error',
      message: error.message
    });
  }
});

// 404 handler
app.use((req, res) => {
  res.status(404).json({
    error: 'Not Found',
    message: `Route ${req.method} ${req.path} not found`
  });
});

// Error handler
app.use((err, req, res, next) => {
  const entry = log.entry({ severity: 'ERROR' }, err.message);
  log.write(entry);
  
  res.status(500).json({
    error: 'Internal Server Error',
    message: process.env.NODE_ENV === 'production' ? 'An error occurred' : err.message
  });
});

// Start server
const PORT = process.env.PORT || 8080;
const server = app.listen(PORT, () => {
  const entry = log.entry({ severity: 'INFO' }, `CloudWeaver GCP Cloud Run API listening on port ${PORT}`);
  log.write(entry);
});

// Graceful shutdown
process.on('SIGTERM', () => {
  const entry = log.entry({ severity: 'INFO' }, 'SIGTERM signal received: closing HTTP server');
  log.write(entry);
  
  server.close(() => {
    process.exit(0);
  });
});

module.exports = app;
