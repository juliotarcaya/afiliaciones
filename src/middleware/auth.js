const jwt = require('jsonwebtoken');
const config = require('../config/config');
const User = require('../models/User.mysql');

const protect = async (req, res, next) => {
  let token;

  if (req.headers.authorization && req.headers.authorization.startsWith('Bearer')) {
    token = req.headers.authorization.split(' ')[1];
  }

  if (!token) {
    return res.status(401).json({
      success: false,
      message: 'No autorizado para acceder a esta ruta'
    });
  }

  try {
    // Verificación con opciones de seguridad
    const decoded = jwt.verify(token, config.jwtSecret, {
      algorithms: ['HS256'],              // Solo permitir HS256
      issuer: 'sistema-auth-api',         // Validar issuer
      audience: 'sistema-auth-client',    // Validar audience
      clockTolerance: 5,                  // 5 segundos de tolerancia
      maxAge: config.jwtExpire            // Validación adicional de edad
    });

    const user = await User.findById(decoded.id);

    if (!user) {
      return res.status(401).json({
        success: false,
        message: 'Usuario no encontrado'
      });
    }

    req.user = user;
    next();
  } catch (error) {
    // Manejo de errores específicos
    let message = 'Token no válido o expirado';

    if (error.name === 'TokenExpiredError') {
      message = 'Token expirado';
    } else if (error.name === 'JsonWebTokenError') {
      message = 'Token inválido';
    } else if (error.name === 'NotBeforeError') {
      message = 'Token aún no es válido';
    }

    return res.status(401).json({
      success: false,
      message
    });
  }
};

module.exports = { protect };
