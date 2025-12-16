require('dotenv').config();

// Validar variables críticas de entorno
const requiredEnvVars = ['JWT_SECRET'];
const missingEnvVars = requiredEnvVars.filter(envVar => !process.env[envVar]);

// Fail fast en producción si faltan variables críticas
if (missingEnvVars.length > 0 && process.env.NODE_ENV === 'production') {
  throw new Error(`CRITICAL: Missing required environment variables: ${missingEnvVars.join(', ')}`);
}

// Advertencia en desarrollo
if (missingEnvVars.length > 0 && process.env.NODE_ENV !== 'test') {
  console.warn('\x1b[33m%s\x1b[0m', `⚠️  WARNING: Using default values for: ${missingEnvVars.join(', ')}`);
  console.warn('\x1b[33m%s\x1b[0m', '⚠️  This is INSECURE for production. Please set proper environment variables.');
  console.warn('\x1b[33m%s\x1b[0m', '⚠️  Run: node scripts/generate-secret.js');
}

// Validar longitud del JWT_SECRET
if (process.env.JWT_SECRET && process.env.JWT_SECRET.length < 64) {
  if (process.env.NODE_ENV === 'production') {
    throw new Error('CRITICAL: JWT_SECRET must be at least 64 characters (128 hex chars recommended)');
  }
  if (process.env.NODE_ENV !== 'test') {
    console.warn('\x1b[33m%s\x1b[0m', '⚠️  WARNING: JWT_SECRET is too short. Use at least 128 hex characters (64 bytes).');
  }
}

module.exports = {
  port: process.env.PORT || 3000,
  jwtSecret: process.env.JWT_SECRET || 'default-dev-secret-INSECURE-change-me',
  jwtExpire: process.env.JWT_EXPIRE || '15m',
  nodeEnv: process.env.NODE_ENV || 'development'
};
