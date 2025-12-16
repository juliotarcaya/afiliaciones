const jwt = require('jsonwebtoken');
const crypto = require('crypto');
const config = require('../config/config');

const generateToken = (userId) => {
  return jwt.sign(
    {
      id: userId,
      sub: 'user-auth',           // Subject del token
      iss: 'sistema-auth-api',     // Issuer
      aud: 'sistema-auth-client'   // Audience
    },
    config.jwtSecret,
    {
      algorithm: 'HS256',           // Algoritmo explícito
      expiresIn: config.jwtExpire,
      jwtid: crypto.randomBytes(16).toString('hex') // ID único
    }
  );
};

module.exports = { generateToken };
