const winston = require('winston');

class Logger {
  constructor(serviceName, logLevel = 'info') {
    this.logger = winston.createLogger({
      level: logLevel,
      format: winston.format.combine(
        winston.format.timestamp(),
        winston.format.errors({ stack: true }),
        winston.format.json()
      ),
      defaultMeta: { service: serviceName },
      transports: [
        new winston.transports.Console({
          format: winston.format.simple()
        }),
        new winston.transports.File({ filename: 'error.log', level: 'error' }),
        new winston.transports.File({ filename: 'combined.log' })
      ]
    });
  }

  info(message, data = {}) {
    this.logger.info(message, data);
  }

  error(message, error = {}) {
    this.logger.error(message, error);
  }

  warn(message, data = {}) {
    this.logger.warn(message, data);
  }

  debug(message, data = {}) {
    this.logger.debug(message, data);
  }
}

class MetricsCollector {
  constructor() {
    this.metrics = {};
  }

  increment(metric, tags = {}) {
    if (!this.metrics[metric]) {
      this.metrics[metric] = 0;
    }
    this.metrics[metric]++;
  }

  gauge(metric, value, tags = {}) {
    this.metrics[metric] = value;
  }

  histogram(metric, value, tags = {}) {
    if (!this.metrics[metric]) {
      this.metrics[metric] = [];
    }
    this.metrics[metric].push(value);
  }

  getMetrics() {
    return this.metrics;
  }

  reset() {
    this.metrics = {};
  }
}

class ConfigLoader {
  constructor(env = process.env.NODE_ENV || 'development') {
    this.env = env;
    this.config = this.loadConfig();
  }

  loadConfig() {
    const configs = {
      development: {
        debug: true,
        logLevel: 'debug',
        port: 3000
      },
      staging: {
        debug: false,
        logLevel: 'info',
        port: 8080
      },
      production: {
        debug: false,
        logLevel: 'warn',
        port: 8080
      }
    };

    return configs[this.env] || configs.development;
  }

  get(key, defaultValue = null) {
    return process.env[key] || this.config[key] || defaultValue;
  }
}

module.exports = {
  Logger,
  MetricsCollector,
  ConfigLoader
};
