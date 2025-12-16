# Análisis de Implementación JWT - Buenas Prácticas

## Estado del Proyecto

### ✅ Aspectos Positivos

1. **Expiración de Tokens**: Se configura correctamente con `expiresIn: config.jwtExpire` (7 días)
2. **Extracción Segura**: El token se extrae del header `Authorization: Bearer` correctamente
3. **Verificación de Token**: Se usa `jwt.verify()` para validar tokens
4. **Manejo de Errores**: Errores de verificación se capturan y retornan 401

---

## ⚠️ Vulnerabilidades y Problemas Encontrados

### 1. **CRÍTICO: Falta Especificar Algoritmo en Signing**

**Ubicación**: `src/utils/jwt.js:5`

**Código Actual**:
```javascript
const generateToken = (userId) => {
  return jwt.sign({ id: userId }, config.jwtSecret, {
    expiresIn: config.jwtExpire
  });
};
```

**Problema**: No se especifica el algoritmo explícitamente, permitiendo que `jsonwebtoken` use el valor por defecto (HS256), pero sin protección contra cambios futuros.

**Riesgo**: Vulnerabilidad potencial si el comportamiento por defecto cambia.

---

### 2. **CRÍTICO: Falta Validación de Algoritmo en Verification**

**Ubicación**: `src/middleware/auth.js:20`

**Código Actual**:
```javascript
const decoded = jwt.verify(token, config.jwtSecret);
```

**Problema**: No se especifica `algorithms` en las opciones de verificación.

**Riesgo**: **Ataque de confusión de algoritmo** - Un atacante podría:
1. Cambiar el algoritmo del token de HS256 a RS256
2. Usar la clave secreta (que es una string) como clave pública
3. Burlar la verificación

**Referencias de Seguridad**:
- [CVE-2015-9235](https://cve.mitre.org/cgi-bin/cvename.cgi?name=CVE-2015-9235) - Algorithm confusion attack
- CHANGELOG de jsonwebtoken menciona fixes de seguridad en v4.2.0 y v5.0.0

---

### 3. **MEDIO: Falta de Claims de Validación Adicionales**

**Ubicación**: `src/utils/jwt.js:5` y `src/middleware/auth.js:20`

**Problema**: No se usan claims estándar de JWT para añadir capas de seguridad:
- `issuer` (iss): Identifica quién emitió el token
- `audience` (aud): Para quién está destinado el token
- `subject` (sub): Tema del token (ej: "user-auth")
- `jwtid` (jti): ID único para prevenir replay attacks

**Riesgo**: Si un token se filtra, podría usarse en contextos no autorizados.

---

### 4. **MEDIO: Secret Débil en Ejemplo**

**Ubicación**: `.env.example:2`

**Código Actual**:
```
JWT_SECRET=tu_clave_secreta_super_segura_cambiame_en_produccion
```

**Problema**: Aunque es solo un ejemplo, debería mostrar mejores prácticas.

**Recomendación**: Usar un secret generado criptográficamente:
```bash
node -e "console.log(require('crypto').randomBytes(64).toString('hex'))"
```

---

### 5. **BAJO: Falta Clock Tolerance**

**Problema**: No se configura `clockTolerance` en la verificación.

**Riesgo**: Tokens pueden ser rechazados en servidores con diferencias de tiempo pequeñas.

---

### 6. **BAJO: Falta Validación de MaxAge**

**Problema**: Aunque se configura `expiresIn`, no hay validación adicional de `maxAge` en verify.

**Beneficio**: Doble capa de validación temporal.

---

## 🔧 Soluciones Recomendadas

### 1. Actualizar `src/utils/jwt.js`

**Cambios**:
```javascript
const jwt = require('jsonwebtoken');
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
      jwtid: require('crypto').randomBytes(16).toString('hex') // ID único
    }
  );
};

module.exports = { generateToken };
```

**Beneficios**:
- ✅ Algoritmo explícito (previene confusión)
- ✅ Claims adicionales para validación
- ✅ ID único para prevenir replay attacks

---

### 2. Actualizar `src/middleware/auth.js`

**Cambios**:
```javascript
const jwt = require('jsonwebtoken');
const config = require('../config/config');
const User = require('../models/User');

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
```

**Beneficios**:
- ✅ Protección contra algorithm confusion attack
- ✅ Validación de issuer/audience
- ✅ Clock tolerance para sincronización de servidores
- ✅ Manejo de errores más específico

---

### 3. Actualizar `.env.example`

**Cambios**:
```env
PORT=3000
# Generar con: node -e "console.log(require('crypto').randomBytes(64).toString('hex'))"
JWT_SECRET=CAMBIAR_POR_SECRET_CRIPTOGRAFICAMENTE_SEGURO_DE_64_BYTES_EN_HEX
JWT_EXPIRE=7d
NODE_ENV=development
```

---

### 4. Crear Script de Generación de Secret

**Nuevo archivo**: `scripts/generate-secret.js`

```javascript
const crypto = require('crypto');

console.log('\n=== Generador de JWT Secret ===\n');
console.log('Copia este secret en tu archivo .env:\n');
console.log('JWT_SECRET=' + crypto.randomBytes(64).toString('hex'));
console.log('\n');
```

**Uso**:
```bash
node scripts/generate-secret.js
```

---

## 📋 Checklist de Implementación

- [ ] Actualizar `src/utils/jwt.js` con algoritmo explícito y claims adicionales
- [ ] Actualizar `src/middleware/auth.js` con validación de algoritmo
- [ ] Generar nuevo JWT_SECRET seguro con el script
- [ ] Actualizar `.env.example` con mejor documentación
- [ ] Actualizar tests para validar nuevos claims
- [ ] Actualizar documentación de la API
- [ ] Hacer testing de integración

---

## 🔍 Testing Recomendado

Después de implementar los cambios, probar:

1. **Tokens válidos**: Deben funcionar normalmente
2. **Tokens con algoritmo diferente**: Deben ser rechazados
3. **Tokens sin issuer/audience**: Deben ser rechazados
4. **Tokens expirados**: Deben ser rechazados con mensaje apropiado
5. **Tokens de otra aplicación**: Deben ser rechazados

---

## 📚 Referencias

- [jsonwebtoken - GitHub](https://github.com/auth0/node-jsonwebtoken)
- [RFC 7519 - JSON Web Token (JWT)](https://tools.ietf.org/html/rfc7519)
- [OWASP - JWT Cheat Sheet](https://cheatsheetseries.owasp.org/cheatsheets/JSON_Web_Token_for_Java_Cheat_Sheet.html)
- [Auth0 - JWT Security Best Practices](https://auth0.com/blog/a-look-at-the-latest-draft-for-jwt-bcp/)

---

## ⚡ Prioridad de Implementación

1. **URGENTE**: Agregar validación de algoritmo en `jwt.verify()` (Previene algorithm confusion)
2. **ALTA**: Especificar algoritmo en `jwt.sign()`
3. **MEDIA**: Agregar claims adicionales (issuer, audience)
4. **BAJA**: Clock tolerance y manejo de errores mejorado

---

**Generado**: 2025-12-14
**MCP Context7**: Documentación de `/auth0/node-jsonwebtoken`
**Estado**: Análisis completo con recomendaciones de seguridad
