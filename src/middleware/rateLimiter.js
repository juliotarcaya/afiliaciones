const rateLimit = require('express-rate-limit');

// Desactivar rate limiting en entorno de test
const isTestEnvironment = process.env.NODE_ENV === 'test';

// Rate limiter para endpoints de autenticación (más estricto)
const authLimiter = isTestEnvironment
  ? (req, res, next) => next() // Bypass en tests
  : rateLimit({
      windowMs: 15 * 60 * 1000, // 15 minutos
      max: 5, // 5 intentos por ventana
      message: {
        success: false,
        message: 'Demasiados intentos de autenticación. Por favor, intenta de nuevo en 15 minutos.'
      },
      standardHeaders: true,
      legacyHeaders: false,
      skipSuccessfulRequests: false
    });

// Rate limiter general para todos los endpoints
const generalLimiter = isTestEnvironment
  ? (req, res, next) => next() // Bypass en tests
  : rateLimit({
      windowMs: 15 * 60 * 1000, // 15 minutos
      max: 100, // 100 peticiones por ventana
      message: {
        success: false,
        message: 'Demasiadas peticiones. Por favor, intenta de nuevo más tarde.'
      },
      standardHeaders: true,
      legacyHeaders: false
    });

module.exports = { authLimiter, generalLimiter };
