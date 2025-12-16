# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Commands

### Development
- `npm start` - Start production server (port 3000)
- `npm run dev` - Start development server with nodemon (auto-restart)

### Testing
- `npm test` - Run all tests with coverage report
- `npm run test:watch` - Run tests in watch mode
- `npx jest __tests__/auth.test.js` - Run specific test file
- `npx jest -t "debe registrar un nuevo usuario"` - Run tests matching pattern

### Environment Setup
- Copy `.env.example` to `.env` before first run
- Required env vars: `PORT`, `JWT_SECRET`, `JWT_EXPIRE`, `NODE_ENV`

## Architecture


# CLAUDE.md

## Resumen del Dominio

El sistema gestiona fichas de afiliación al Partido Justicialista (PJ), asegurando el cumplimiento de normativas electorales y validaciones oficiales. Permite alta, validación, consulta, auditoría y envío de fichas al tribunal electoral.

## Reglas de Negocio

- **Campos obligatorios:** nombre, apellido, DNI (8 dígitos), domicilio, clase (4 dígitos), fecha de nacimiento, distrito electoral, partido/departamento, cuartel/pedanía, ciudad/localidad, hijo de, y de, valle, número (6 dígitos).
- **Validaciones:**
  - Formato y longitud de cada campo.
  - Unicidad de DNI y número de ficha.
  - Edad mínima: 18 años cumplidos.
  - No estar afiliado a otros partidos (consultar https://afiliados.pjn.gov.ar/consulta/nueva con sexo y DNI).
  - Validar contra padrón electoral de Córdoba (autocompletar campos relacionados).
- **Estados de ficha:** "pendiente de enviar", "enviada", "rechazada", "anulada". Transiciones controladas por reglas de negocio.
- **Auditoría:** registrar usuario y fecha de creación/modificación de cada ficha.
- **Envío:** fichas marcadas como "enviada" deben poder listarse por fecha/número de envío y responsable.

## Arquitectura y Estándares

- **Separación de responsabilidades:**
  - Controladores: solo orquestan peticiones y respuestas.
  - Servicios: lógica de negocio y validaciones.
  - Repositorios: acceso a datos (ORM/SQLAlchemy).
  - Modelos: definición de entidades y esquemas.
- **Framework recomendado:** FastAPI (Python) por rendimiento y tipado.
- **Paginación y filtros:** obligatorios en endpoints de consulta.
- **Asincronía:** usar tareas en background para procesos pesados.
- **Despliegue:** preparado para AWS (EC2/Elastic Beanstalk, RDS/Aurora), stateless, variables de entorno para configuración.

## Pruebas

- Tests unitarios para cada validación y transición de estado.
- Tests de integración para flujos principales.
- Cobertura mínima recomendada: 80%.
- No usar datos reales en fixtures ni ejemplos.

## Seguridad

- No exponer datos sensibles en logs ni respuestas.
- Autenticación y autorización robusta (JWT, roles, permisos).
- Validación exhaustiva de entradas (pydantic models).
- Variables de entorno para credenciales y configuración sensible.
- Protección contra ataques comunes (rate limiting, CORS, CSRF si aplica).

## Despliegue y Escalabilidad

- Pool de conexiones a base de datos.
- Logs estructurados y auditables.
- Documentación OpenAPI/Swagger generada automáticamente.
- Preparado para escalado horizontal.

## Estilo de Código

- Seguir PEP8.
- Nombres en inglés para entidades técnicas.
- Comentarios y docstrings claros.
- Lógica de negocio fuera de controladores.

## Checklist para Pull Requests

- [ ] Cumple reglas de negocio y validaciones.
- [ ] Incluye tests unitarios y de integración.
- [ ] No expone datos sensibles.
- [ ] Documentación y comentarios actualizados.
- [ ] Variables de entorno usadas para configuración.
- [ ] Código revisado y formateado según PEP8.

## Ejemplo de estructura de carpetas

```
src/
  controllers/
  services/
  repositories/
  models/
  routes/
  utils/
  config/
```

## Ejemplo de validación en servicio

```python
class AffiliateService:
    def validate_affiliate_data(self, data):
        if len(data['dni']) != 8 or not data['dni'].isdigit():
            raise InvalidFichaDataError('DNI must be 8 digits')
        # ...más validaciones...
```

## Ejemplo de test unitario

```python
def test_affiliate_must_be_adult():
    with pytest.raises(InvalidFichaDataError):
        AffiliateService().validate_affiliate_data({
            'fecha_nacimiento': '2010-01-01',
            # ...otros campos...
        })
```

## Guía para agregar nuevas validaciones

1. Agregar lógica en el servicio correspondiente.
2. Escribir test unitario para la nueva validación.
3. Documentar el cambio en este archivo.

---

Este documento debe ser revisado y actualizado con cada cambio relevante en las reglas de negocio o arquitectura.
This is an **in-memory authentication system** with no database. The `User` model (src/models/User.js) is a singleton class that stores users in a simple array. Data is lost on server restart. The `deleteAll()` method exists primarily for test cleanup.

### Request Flow
1. **Route** (src/routes/authRoutes.js) - Defines endpoint and chains middleware
2. **Validators** (src/middleware/validators.js) - Express-validator chains validate input
3. **`validate` middleware** - Checks validation results, returns 400 if errors
4. **Controller** (src/controllers/authController.js) - Business logic and response
5. **Error Handler** (src/middleware/errorHandler.js) - Catches unhandled errors

### Authentication Flow
- Register/Login returns JWT token generated by `utils/jwt.js`
- Protected routes use `middleware/auth.js` `protect` function
- `protect` extracts token from `Authorization: Bearer <token>` header
- Token decoded to get user ID, user fetched and attached to `req.user`
- Controller accesses authenticated user via `req.user`

### Response Format
All API responses follow this structure:
```javascript
{
  success: true/false,
  message: "...",      // Optional
  data: {...},         // On success
  errors: [...]        // On validation failure
}
```

### Password Security
Passwords are hashed using bcryptjs with salt rounds of 10. User model methods handle hashing on create and comparison on login. Passwords are never returned in responses (destructured out).

### Middleware Chaining
Routes chain middleware left-to-right:
```javascript
router.post('/register', registerValidation, validate, register);
```
This pattern ensures validation always runs before controllers.

### Testing Patterns
- Tests use supertest to make HTTP requests to the Express app
- `beforeEach` calls `User.deleteAll()` to reset state
- Tests verify both success responses and error cases
- JWT tokens are extracted from responses and used in subsequent requests
