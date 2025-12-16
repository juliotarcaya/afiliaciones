# Sistema de Autenticación

Sistema de autenticación completo con Express.js, JWT y bcrypt.

## Características

- Registro de usuarios con validación de datos
- Login con generación de tokens JWT
- Protección de rutas con middleware de autenticación
- Hash de contraseñas con bcrypt
- Validación de datos con express-validator
- Manejo de errores centralizado
- Tests completos con Jest y Supertest

## Instalación

```bash
npm install
```

## Configuración

Copia el archivo `.env.example` a `.env` y configura las variables de entorno:

```env
PORT=3000
JWT_SECRET=tu_clave_secreta_super_segura_cambiame_en_produccion
JWT_EXPIRE=7d
NODE_ENV=development
```

## Uso

### Iniciar el servidor

```bash
npm start
```

### Modo desarrollo

```bash
npm run dev
```

### Ejecutar tests

```bash
npm test
```

## Endpoints

### POST /api/auth/register

Registra un nuevo usuario.

**Body:**
```json
{
  "name": "Juan Pérez",
  "email": "juan@example.com",
  "password": "password123"
}
```

**Respuesta exitosa (201):**
```json
{
  "success": true,
  "message": "Usuario registrado exitosamente",
  "data": {
    "user": {
      "id": 1,
      "name": "Juan Pérez",
      "email": "juan@example.com",
      "createdAt": "2024-01-01T00:00:00.000Z"
    },
    "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
  }
}
```

### POST /api/auth/login

Inicia sesión con credenciales de usuario.

**Body:**
```json
{
  "email": "juan@example.com",
  "password": "password123"
}
```

**Respuesta exitosa (200):**
```json
{
  "success": true,
  "message": "Login exitoso",
  "data": {
    "user": {
      "id": 1,
      "name": "Juan Pérez",
      "email": "juan@example.com",
      "createdAt": "2024-01-01T00:00:00.000Z"
    },
    "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
  }
}
```

### GET /api/auth/profile

Obtiene el perfil del usuario autenticado (ruta protegida).

**Headers:**
```
Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
```

**Respuesta exitosa (200):**
```json
{
  "success": true,
  "data": {
    "user": {
      "id": 1,
      "name": "Juan Pérez",
      "email": "juan@example.com",
      "createdAt": "2024-01-01T00:00:00.000Z"
    }
  }
}
```

## Estructura del Proyecto

```
sistemaAutenticacion/
├── src/
│   ├── config/
│   │   └── config.js
│   ├── controllers/
│   │   └── authController.js
│   ├── middleware/
│   │   ├── auth.js
│   │   ├── errorHandler.js
│   │   └── validators.js
│   ├── models/
│   │   └── User.js
│   ├── routes/
│   │   └── authRoutes.js
│   ├── utils/
│   │   └── jwt.js
│   ├── app.js
│   └── server.js
├── __tests__/
│   ├── auth.test.js
│   └── user.test.js
├── .env
├── .env.example
├── .gitignore
├── package.json
└── README.md
```

## Validaciones

### Registro
- Email: debe ser un email válido
- Password: mínimo 6 caracteres
- Name: mínimo 2 caracteres, no puede estar vacío

### Login
- Email: debe ser un email válido
- Password: requerido

## Manejo de Errores

El sistema incluye manejo de errores centralizado que captura:
- Errores de validación (400)
- Errores de autenticación (401)
- Rutas no encontradas (404)
- Errores internos del servidor (500)

## Seguridad

- Contraseñas hasheadas con bcrypt (salt rounds: 10)
- Tokens JWT con expiración configurable
- Validación de datos en todas las entradas
- Middleware de autenticación para rutas protegidas
- No se exponen contraseñas en las respuestas

## Tests

El proyecto incluye tests completos para:
- Registro de usuarios
- Login
- Obtención de perfil
- Validaciones
- Manejo de errores
- Modelo de usuario

Ejecuta `npm test` para ver la cobertura de código.
