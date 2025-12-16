# 🎯 Guía Práctica - Cómo Usar Este Sistema

## ¿Qué es esto?

Este es un **sistema de autenticación JWT completo** listo para usar.

**✅ NO necesita base de datos** - Usa memoria (perfecto para aprender y desarrollar)
**✅ Ya está funcionando** - Solo necesitas probarlo
**✅ Seguro** - Implementa las mejores prácticas de seguridad

---

## 📍 PARTE 1: PROBANDO EL SISTEMA (Ahora Mismo)

### Opción A: Usar el Navegador (Más Fácil)

1. **Verificar que funciona:**
   - Abre tu navegador
   - Ve a: http://localhost:3000
   - Deberías ver: `{"success":true,"message":"API de autenticación funcionando correctamente"}`

### Opción B: Usar Postman/Thunder Client (Recomendado)

#### 1. **Registrar un Usuario**

**Endpoint:** `POST http://localhost:3000/api/auth/register`

**Body (JSON):**
```json
{
  "name": "Juan Pérez",
  "email": "juan@example.com",
  "password": "password123"
}
```

**Respuesta Esperada:**
```json
{
  "success": true,
  "message": "Usuario registrado exitosamente",
  "data": {
    "user": {
      "id": "xxx-xxx-xxx",
      "name": "Juan Pérez",
      "email": "juan@example.com"
    },
    "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
  }
}
```

**⚠️ Copia el TOKEN** - Lo necesitarás para los siguientes pasos

---

#### 2. **Hacer Login**

**Endpoint:** `POST http://localhost:3000/api/auth/login`

**Body (JSON):**
```json
{
  "email": "juan@example.com",
  "password": "password123"
}
```

**Respuesta Esperada:**
```json
{
  "success": true,
  "message": "Login exitoso",
  "data": {
    "user": {
      "id": "xxx-xxx-xxx",
      "name": "Juan Pérez",
      "email": "juan@example.com"
    },
    "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
  }
}
```

---

#### 3. **Obtener Perfil (Ruta Protegida)**

**Endpoint:** `GET http://localhost:3000/api/auth/profile`

**Headers:**
```
Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
```

**⚠️ IMPORTANTE:** Reemplaza el token con el que copiaste antes

**Respuesta Esperada:**
```json
{
  "success": true,
  "data": {
    "user": {
      "id": "xxx-xxx-xxx",
      "name": "Juan Pérez",
      "email": "juan@example.com"
    }
  }
}
```

---

### Opción C: Usar cURL (Terminal)

```bash
# 1. Registrar usuario
curl -X POST http://localhost:3000/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{"name":"Juan Pérez","email":"juan@example.com","password":"password123"}'

# 2. Login
curl -X POST http://localhost:3000/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email":"juan@example.com","password":"password123"}'

# 3. Obtener perfil (reemplaza TOKEN con el token que recibiste)
curl -X GET http://localhost:3000/api/auth/profile \
  -H "Authorization: Bearer TOKEN_AQUI"
```

---

## 🔧 PARTE 2: ¿NECESITA BASE DE DATOS?

### Respuesta Corta: **NO**

Este sistema usa **memoria** (un array en JavaScript) para guardar usuarios.

### ¿Qué significa esto?

**Ventajas:**
- ✅ No necesitas instalar MySQL, MongoDB, ni nada
- ✅ Funciona inmediatamente
- ✅ Perfecto para aprender y desarrollar
- ✅ Ideal para prototipos

**Desventajas:**
- ❌ Los datos se pierden al reiniciar el servidor
- ❌ No sirve para producción con usuarios reales

### Cuando SÍ Necesitarás Base de Datos

Cuando quieras:
- Guardar usuarios permanentemente
- Desplegar a producción
- Tener múltiples instancias del servidor

**Más adelante te explico cómo migrar a una base de datos** (es fácil).

---

## 🚀 PARTE 3: IMPLEMENTAR EN TU NUEVO PROYECTO

### Opción A: Usar Este Proyecto Como Base

Si tu nuevo proyecto es una API:

1. **Copia este proyecto completo**
2. **Agrega tus propias rutas**
3. **Usa el middleware `protect` para proteger rutas**

**Ejemplo:**

```javascript
// src/routes/misRutas.js
const express = require('express');
const router = express.Router();
const { protect } = require('../middleware/auth');

// Ruta pública
router.get('/productos', (req, res) => {
  res.json({ productos: [...] });
});

// Ruta protegida (solo usuarios autenticados)
router.post('/productos', protect, (req, res) => {
  // req.user contiene los datos del usuario autenticado
  const usuario = req.user;
  res.json({
    message: `Producto creado por ${usuario.name}`,
    usuario: usuario
  });
});

module.exports = router;
```

```javascript
// src/app.js
const misRutas = require('./routes/misRutas');

// ... código existente ...

app.use('/api', misRutas);  // Agrega tus rutas
```

---

### Opción B: Integrar en un Proyecto Existente

Si ya tienes un proyecto, copia estos archivos:

**Archivos Esenciales:**
```
src/
├── middleware/
│   ├── auth.js           ← Protege rutas
│   ├── validators.js     ← Validación de datos
│   └── rateLimiter.js    ← Protección contra ataques
├── models/
│   └── User.js           ← Modelo de usuario
├── utils/
│   └── jwt.js            ← Generación de tokens
└── routes/
    └── authRoutes.js     ← Rutas de autenticación
```

**Dependencias a instalar:**
```bash
npm install express jsonwebtoken bcryptjs express-validator helmet express-rate-limit cors dotenv
```

**Variables de entorno (.env):**
```env
JWT_SECRET=<tu-secret-aqui>
JWT_EXPIRE=15m
ALLOWED_ORIGINS=http://localhost:3000
```

---

## 📱 PARTE 4: EJEMPLO DE USO EN FRONTEND

### JavaScript Vanilla / React / Vue

```javascript
// 1. Registro
async function registrar() {
  const response = await fetch('http://localhost:3000/api/auth/register', {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json'
    },
    body: JSON.stringify({
      name: 'Juan Pérez',
      email: 'juan@example.com',
      password: 'password123'
    })
  });

  const data = await response.json();

  if (data.success) {
    // Guardar token
    localStorage.setItem('token', data.data.token);
    console.log('Usuario registrado:', data.data.user);
  }
}

// 2. Login
async function login() {
  const response = await fetch('http://localhost:3000/api/auth/login', {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json'
    },
    body: JSON.stringify({
      email: 'juan@example.com',
      password: 'password123'
    })
  });

  const data = await response.json();

  if (data.success) {
    // Guardar token
    localStorage.setItem('token', data.data.token);
    console.log('Login exitoso:', data.data.user);
  }
}

// 3. Obtener perfil (ruta protegida)
async function obtenerPerfil() {
  const token = localStorage.getItem('token');

  const response = await fetch('http://localhost:3000/api/auth/profile', {
    method: 'GET',
    headers: {
      'Authorization': `Bearer ${token}`
    }
  });

  const data = await response.json();

  if (data.success) {
    console.log('Perfil del usuario:', data.data.user);
  }
}

// 4. Hacer petición a ruta protegida
async function crearProducto() {
  const token = localStorage.getItem('token');

  const response = await fetch('http://localhost:3000/api/productos', {
    method: 'POST',
    headers: {
      'Authorization': `Bearer ${token}`,
      'Content-Type': 'application/json'
    },
    body: JSON.stringify({
      nombre: 'Mi Producto',
      precio: 100
    })
  });

  const data = await response.json();
  console.log(data);
}
```

---

## 🎓 PARTE 5: ENTENDIENDO EL FLUJO

### Flujo de Autenticación

```
1. Usuario se registra
   ↓
2. Backend crea usuario y genera TOKEN
   ↓
3. Frontend guarda TOKEN (localStorage)
   ↓
4. Usuario hace petición a ruta protegida
   ↓
5. Frontend envía TOKEN en header Authorization
   ↓
6. Backend verifica TOKEN
   ↓
7. Si es válido: procesa petición
   Si no es válido: retorna 401
```

### ¿Qué es un JWT Token?

Un JWT es como una "credencial digital" que:
- Se genera cuando el usuario hace login
- Se envía en cada petición
- Expira después de 15 minutos (configurable)
- Contiene información del usuario (id, email, etc.)

**Ejemplo de token:**
```
eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpZCI6IjEyMyIsImlhdCI6MTYzNjM4MDAwMH0.abcdef123456
```

---

## 🛡️ SEGURIDAD IMPLEMENTADA

Tu sistema tiene:

- ✅ **Passwords hasheados** - Nadie puede ver las contraseñas reales
- ✅ **Tokens firmados** - No se pueden falsificar
- ✅ **Rate Limiting** - Máximo 5 intentos de login en 15 minutos
- ✅ **CORS configurado** - Solo orígenes permitidos pueden acceder
- ✅ **Helmet headers** - Protección contra XSS, clickjacking, etc.
- ✅ **Validación de datos** - Previene inyecciones

---

## 🔄 MIGRAR A BASE DE DATOS (FUTURO)

### Cuando estés listo para usar una base de datos real:

**Con MongoDB:**
```bash
npm install mongoose
```

**Con PostgreSQL:**
```bash
npm install pg sequelize
```

**Con MySQL:**
```bash
npm install mysql2 sequelize
```

Solo necesitarás modificar `src/models/User.js` para usar el ORM de tu base de datos.

El resto del código (rutas, middleware, controladores) **NO cambia**.

---

## 📞 COMANDOS ÚTILES

```bash
# Iniciar servidor en desarrollo
npm run dev

# Iniciar servidor en producción
npm start

# Ejecutar tests
npm test

# Generar nuevo JWT_SECRET
node scripts/generate-secret.js

# Detener servidor
Ctrl + C
```

---

## ❓ PREGUNTAS FRECUENTES

### ¿Cómo agrego más campos al usuario?

Edita `src/models/User.js`:

```javascript
static async create({ email, password, name, telefono, edad }) {
  // Agregar campos adicionales
}
```

### ¿Cómo protejo una ruta?

Usa el middleware `protect`:

```javascript
const { protect } = require('../middleware/auth');

router.get('/mi-ruta-protegida', protect, (req, res) => {
  // Esta ruta requiere autenticación
  res.json({ usuario: req.user });
});
```

### ¿Cómo cambio la duración del token?

Edita `.env`:

```env
JWT_EXPIRE=30m  # 30 minutos
JWT_EXPIRE=1h   # 1 hora
JWT_EXPIRE=7d   # 7 días (no recomendado para producción)
```

### ¿Dónde veo los errores?

En la consola donde ejecutaste `npm run dev`.

### ¿Los datos se guardan permanentemente?

**NO** - Con la configuración actual se pierden al reiniciar el servidor.
**Para producción:** Necesitarás una base de datos.

---

## 🎯 PRÓXIMOS PASOS

1. **✅ Prueba el sistema ahora** (usa Postman o cURL)
2. **✅ Entiende el flujo** (lee la sección "Entendiendo el Flujo")
3. **✅ Agrega tus propias rutas** protegidas con `protect`
4. **✅ Integra con tu frontend**
5. **Más adelante:** Migra a una base de datos real

---

## 📚 ARCHIVOS DE DOCUMENTACIÓN

- `ANALISIS_JWT_BUENAS_PRACTICAS.md` - Análisis de seguridad completo
- `MEJORAS_SEGURIDAD_IMPLEMENTADAS.md` - Mejoras implementadas
- `CLAUDE.md` - Documentación del proyecto
- `README.md` - Información general

---

**¿Necesitas ayuda?** Lee los archivos de documentación o experimenta con el código. Todo está comentado y explicado.

**¡Tu sistema está listo para usar!** 🚀
