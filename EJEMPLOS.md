# Ejemplos de Uso

Este archivo contiene ejemplos prácticos para probar la API de autenticación.

## 1. Registrar un nuevo usuario

```bash
curl -X POST http://localhost:3000/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Juan Pérez",
    "email": "juan@example.com",
    "password": "password123"
  }'
```

**Respuesta esperada:**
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

## 2. Iniciar sesión

```bash
curl -X POST http://localhost:3000/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "email": "juan@example.com",
    "password": "password123"
  }'
```

**Respuesta esperada:**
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

## 3. Obtener perfil (con token)

Primero, guarda el token de la respuesta anterior, luego:

```bash
curl -X GET http://localhost:3000/api/auth/profile \
  -H "Authorization: Bearer TU_TOKEN_AQUI"
```

**Respuesta esperada:**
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

## Ejemplos de Errores

### Email duplicado

```bash
# Registrar el mismo usuario dos veces
curl -X POST http://localhost:3000/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Juan Pérez",
    "email": "juan@example.com",
    "password": "password123"
  }'
```

**Respuesta (400):**
```json
{
  "success": false,
  "message": "El usuario ya existe"
}
```

### Email inválido

```bash
curl -X POST http://localhost:3000/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Test",
    "email": "email-invalido",
    "password": "password123"
  }'
```

**Respuesta (400):**
```json
{
  "success": false,
  "errors": [
    {
      "field": "email",
      "message": "Por favor proporciona un email válido"
    }
  ]
}
```

### Contraseña muy corta

```bash
curl -X POST http://localhost:3000/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Test",
    "email": "test@example.com",
    "password": "123"
  }'
```

**Respuesta (400):**
```json
{
  "success": false,
  "errors": [
    {
      "field": "password",
      "message": "La contraseña debe tener al menos 6 caracteres"
    }
  ]
}
```

### Credenciales incorrectas

```bash
curl -X POST http://localhost:3000/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "email": "juan@example.com",
    "password": "passwordIncorrecto"
  }'
```

**Respuesta (401):**
```json
{
  "success": false,
  "message": "Credenciales inválidas"
}
```

### Sin token de autorización

```bash
curl -X GET http://localhost:3000/api/auth/profile
```

**Respuesta (401):**
```json
{
  "success": false,
  "message": "No autorizado para acceder a esta ruta"
}
```

### Token inválido o expirado

```bash
curl -X GET http://localhost:3000/api/auth/profile \
  -H "Authorization: Bearer token_invalido"
```

**Respuesta (401):**
```json
{
  "success": false,
  "message": "Token no válido o expirado"
}
```

## Usando Postman o Thunder Client

### 1. Registro
- **Method:** POST
- **URL:** `http://localhost:3000/api/auth/register`
- **Headers:** `Content-Type: application/json`
- **Body (raw JSON):**
  ```json
  {
    "name": "Juan Pérez",
    "email": "juan@example.com",
    "password": "password123"
  }
  ```

### 2. Login
- **Method:** POST
- **URL:** `http://localhost:3000/api/auth/login`
- **Headers:** `Content-Type: application/json`
- **Body (raw JSON):**
  ```json
  {
    "email": "juan@example.com",
    "password": "password123"
  }
  ```

### 3. Obtener Perfil
- **Method:** GET
- **URL:** `http://localhost:3000/api/auth/profile`
- **Headers:**
  - `Authorization: Bearer [tu_token_aqui]`

## Notas Importantes

- Reemplaza `TU_TOKEN_AQUI` con el token real recibido al registrarte o iniciar sesión
- Los tokens tienen una expiración de 7 días por defecto (configurable en `.env`)
- Las contraseñas nunca se devuelven en las respuestas de la API
- Todos los endpoints responden con JSON
