# 🏗️ Arquitectura del Sistema de Autenticación Empresarial

## 📋 Visión General

Sistema de autenticación y autorización **escalable y reutilizable** para múltiples proyectos, con control de acceso basado en roles (RBAC) y permisos granulares.

---

## 🎯 Objetivos

1. **Reutilizable**: Funciona en cualquier proyecto sin modificaciones mayores
2. **Escalable**: Soporta miles de usuarios, roles y permisos
3. **Flexible**: Roles y permisos configurables dinámicamente
4. **Seguro**: Mejores prácticas de seguridad implementadas
5. **Multi-tenant**: Opcional para SaaS (preparado para el futuro)

---

## 🗄️ Modelo de Datos

### Estructura de Tablas

```
┌─────────────┐         ┌──────────────┐         ┌─────────────┐
│   users     │────┬───▶│  user_roles  │◀───┬────│    roles    │
└─────────────┘    │    └──────────────┘    │    └─────────────┘
                   │                        │            │
                   │                        │            │
                   │    ┌──────────────┐    │            │
                   └───▶│refresh_tokens│    │            │
                        └──────────────┘    │            │
                                            │            ▼
                        ┌──────────────┐    │    ┌──────────────┐
                        │ audit_logs   │◀───┘    │role_permissions│
                        └──────────────┘         └──────────────┘
                                                        │
                                                        ▼
                                                 ┌─────────────┐
                                                 │ permissions │
                                                 └─────────────┘
```

### 1. Tabla `users` (Ya existe)
```sql
CREATE TABLE users (
  id CHAR(36) PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  email VARCHAR(255) UNIQUE NOT NULL,
  password VARCHAR(255) NOT NULL,
  is_active BOOLEAN DEFAULT TRUE,
  email_verified BOOLEAN DEFAULT FALSE,
  email_verified_at TIMESTAMP NULL,
  last_login TIMESTAMP NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);
```

### 2. Tabla `roles` (Nueva)
```sql
CREATE TABLE roles (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(50) UNIQUE NOT NULL,
  slug VARCHAR(50) UNIQUE NOT NULL,
  description TEXT,
  is_system BOOLEAN DEFAULT FALSE,  -- No se puede eliminar
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);
```

**Roles del Sistema por Defecto:**
- `super_admin` - Acceso total al sistema
- `admin` - Administrador de proyecto
- `manager` - Gestor de equipo
- `user` - Usuario estándar
- `guest` - Usuario invitado (solo lectura)

### 3. Tabla `permissions` (Nueva)
```sql
CREATE TABLE permissions (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  slug VARCHAR(100) UNIQUE NOT NULL,
  resource VARCHAR(50) NOT NULL,      -- users, products, orders, etc.
  action VARCHAR(50) NOT NULL,        -- create, read, update, delete
  description TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  UNIQUE KEY unique_permission (resource, action)
);
```

**Formato de permisos:** `resource:action`
- Ejemplos: `users:create`, `users:read`, `users:update`, `users:delete`
- Wildcards: `users:*` (todos los permisos sobre users), `*:read` (leer todo)

### 4. Tabla `user_roles` (Nueva - Many-to-Many)
```sql
CREATE TABLE user_roles (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id CHAR(36) NOT NULL,
  role_id INT NOT NULL,
  granted_by CHAR(36),               -- Quién asignó el rol
  granted_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  expires_at TIMESTAMP NULL,         -- Para roles temporales
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
  FOREIGN KEY (role_id) REFERENCES roles(id) ON DELETE CASCADE,
  FOREIGN KEY (granted_by) REFERENCES users(id) ON DELETE SET NULL,
  UNIQUE KEY unique_user_role (user_id, role_id)
);
```

### 5. Tabla `role_permissions` (Nueva - Many-to-Many)
```sql
CREATE TABLE role_permissions (
  id INT AUTO_INCREMENT PRIMARY KEY,
  role_id INT NOT NULL,
  permission_id INT NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (role_id) REFERENCES roles(id) ON DELETE CASCADE,
  FOREIGN KEY (permission_id) REFERENCES permissions(id) ON DELETE CASCADE,
  UNIQUE KEY unique_role_permission (role_id, permission_id)
);
```

### 6. Tabla `user_permissions` (Nueva - Permisos directos)
```sql
-- Permisos asignados directamente a usuarios (sobrescriben roles)
CREATE TABLE user_permissions (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id CHAR(36) NOT NULL,
  permission_id INT NOT NULL,
  type ENUM('grant', 'deny') DEFAULT 'grant',  -- Conceder o denegar
  granted_by CHAR(36),
  granted_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  expires_at TIMESTAMP NULL,
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
  FOREIGN KEY (permission_id) REFERENCES permissions(id) ON DELETE CASCADE,
  FOREIGN KEY (granted_by) REFERENCES users(id) ON DELETE SET NULL,
  UNIQUE KEY unique_user_permission (user_id, permission_id)
);
```

---

## 🔐 Sistema de Permisos

### Jerarquía de Permisos (Orden de Evaluación)

1. **Permisos Denegados Directos** (`user_permissions` con `type='deny'`)
2. **Permisos Concedidos Directos** (`user_permissions` con `type='grant'`)
3. **Permisos de Roles** (`role_permissions`)
4. **Rol `super_admin`** (bypass - acceso a todo)

### Recursos y Acciones Comunes

#### Recursos Base
```javascript
const RESOURCES = {
  USERS: 'users',
  ROLES: 'roles',
  PERMISSIONS: 'permissions',
  SETTINGS: 'settings',
  AUDIT_LOGS: 'audit_logs'
};

const ACTIONS = {
  CREATE: 'create',
  READ: 'read',
  UPDATE: 'update',
  DELETE: 'delete',
  LIST: 'list',
  MANAGE: 'manage'  // CRUD completo
};
```

#### Permisos Predefinidos
```javascript
// Administración de usuarios
'users:create'
'users:read'
'users:update'
'users:delete'
'users:list'
'users:manage'        // Equivale a todos los anteriores

// Administración de roles
'roles:create'
'roles:read'
'roles:update'
'roles:delete'
'roles:assign'        // Asignar roles a usuarios

// Administración de permisos
'permissions:create'
'permissions:read'
'permissions:update'
'permissions:delete'
'permissions:assign'  // Asignar permisos a roles/usuarios

// Sistema
'settings:read'
'settings:update'
'audit_logs:read'
```

---

## 📊 Configuración de Roles por Defecto

### Super Admin
```javascript
{
  name: 'Super Administrador',
  slug: 'super_admin',
  is_system: true,
  permissions: ['*:*']  // Acceso total
}
```

### Admin
```javascript
{
  name: 'Administrador',
  slug: 'admin',
  is_system: true,
  permissions: [
    'users:manage',
    'roles:read',
    'roles:assign',
    'settings:update',
    'audit_logs:read'
  ]
}
```

### Manager
```javascript
{
  name: 'Gerente',
  slug: 'manager',
  is_system: false,
  permissions: [
    'users:read',
    'users:list',
    'users:update',
    // Agregar permisos específicos del proyecto
  ]
}
```

### User
```javascript
{
  name: 'Usuario',
  slug: 'user',
  is_system: true,
  permissions: [
    'users:read',      // Solo su propio perfil
    // Agregar permisos específicos del proyecto
  ]
}
```

### Guest
```javascript
{
  name: 'Invitado',
  slug: 'guest',
  is_system: true,
  permissions: [
    '*:read'  // Solo lectura en todo
  ]
}
```

---

## 🔌 API Endpoints

### Autenticación (Ya implementados)
```
POST   /api/auth/register          - Registrar usuario
POST   /api/auth/login             - Iniciar sesión
GET    /api/auth/profile           - Obtener perfil
POST   /api/auth/logout            - Cerrar sesión
POST   /api/auth/refresh           - Refrescar token
POST   /api/auth/forgot-password   - Recuperar contraseña
POST   /api/auth/reset-password    - Restablecer contraseña
```

### Gestión de Usuarios (Nuevos)
```
GET    /api/users                  - Listar usuarios (paginado)
GET    /api/users/:id              - Obtener usuario
PUT    /api/users/:id              - Actualizar usuario
DELETE /api/users/:id              - Eliminar usuario
PATCH  /api/users/:id/activate     - Activar/desactivar usuario
GET    /api/users/:id/roles        - Roles del usuario
POST   /api/users/:id/roles        - Asignar rol a usuario
DELETE /api/users/:id/roles/:roleId - Quitar rol de usuario
GET    /api/users/:id/permissions  - Permisos del usuario
POST   /api/users/:id/permissions  - Asignar permiso directo
```

### Gestión de Roles (Nuevos)
```
GET    /api/roles                  - Listar roles
POST   /api/roles                  - Crear rol
GET    /api/roles/:id              - Obtener rol
PUT    /api/roles/:id              - Actualizar rol
DELETE /api/roles/:id              - Eliminar rol
GET    /api/roles/:id/permissions  - Permisos del rol
POST   /api/roles/:id/permissions  - Asignar permiso a rol
DELETE /api/roles/:id/permissions/:permId - Quitar permiso
GET    /api/roles/:id/users        - Usuarios con este rol
```

### Gestión de Permisos (Nuevos)
```
GET    /api/permissions            - Listar permisos
POST   /api/permissions            - Crear permiso
GET    /api/permissions/:id        - Obtener permiso
PUT    /api/permissions/:id        - Actualizar permiso
DELETE /api/permissions/:id        - Eliminar permiso
```

### Auditoría (Nuevos)
```
GET    /api/audit-logs             - Listar logs de auditoría
GET    /api/audit-logs/:id         - Obtener log específico
GET    /api/audit-logs/user/:userId - Logs de un usuario
```

---

## 🛡️ Middleware de Autorización

### Uso en Rutas

```javascript
// Verificar autenticación
router.get('/profile', auth.protect, getProfile);

// Verificar rol específico
router.get('/admin', auth.protect, auth.hasRole('admin'), adminDashboard);

// Verificar múltiples roles (OR)
router.get('/staff', auth.protect, auth.hasAnyRole(['admin', 'manager']), staffArea);

// Verificar todos los roles (AND)
router.get('/special', auth.protect, auth.hasAllRoles(['admin', 'manager']), specialArea);

// Verificar permiso específico
router.post('/users', auth.protect, auth.hasPermission('users:create'), createUser);

// Verificar múltiples permisos (OR)
router.get('/data', auth.protect, auth.hasAnyPermission(['users:read', 'products:read']), getData);

// Verificar todos los permisos (AND)
router.post('/import', auth.protect, auth.hasAllPermissions(['users:create', 'users:update']), importUsers);

// Verificar propiedad del recurso (el usuario solo puede modificar sus propios datos)
router.put('/users/:id', auth.protect, auth.isOwnerOrHasPermission('users:update'), updateUser);
```

---

## 🔄 Flujo de Autorización

```
1. Request → protect middleware
   ↓
2. Verificar JWT token
   ↓
3. Cargar usuario desde DB (con roles y permisos)
   ↓
4. Adjuntar a req.user (incluye roles y permisos)
   ↓
5. hasPermission middleware
   ↓
6. Verificar permisos:
   - ¿Es super_admin? → ✅ Permitir
   - ¿Tiene permiso denegado directo? → ❌ Denegar
   - ¿Tiene permiso concedido directo? → ✅ Permitir
   - ¿Algún rol tiene el permiso? → ✅ Permitir
   - ↓
   ❌ Denegar (403 Forbidden)
```

---

## 📦 Estructura de Archivos

```
src/
├── models/
│   ├── User.mysql.js              ✅ (existente, actualizar)
│   ├── Role.js                    🆕
│   ├── Permission.js              🆕
│   ├── UserRole.js                🆕
│   ├── RolePermission.js          🆕
│   └── UserPermission.js          🆕
├── middleware/
│   ├── auth.js                    ✅ (existente, actualizar)
│   └── authorization.js           🆕
├── controllers/
│   ├── authController.js          ✅ (existente)
│   ├── userController.js          🆕
│   ├── roleController.js          🆕
│   ├── permissionController.js    🆕
│   └── auditController.js         🆕
├── routes/
│   ├── authRoutes.js              ✅ (existente)
│   ├── userRoutes.js              🆕
│   ├── roleRoutes.js              🆕
│   ├── permissionRoutes.js        🆕
│   └── auditRoutes.js             🆕
├── services/
│   ├── authService.js             🆕
│   ├── permissionService.js       🆕
│   └── auditService.js            🆕
├── utils/
│   ├── permissions.js             🆕 (constantes)
│   └── rbac.js                    🆕 (helpers)
└── database/
    ├── migrations/
    │   ├── 001_create_users.sql
    │   ├── 002_create_roles.sql       🆕
    │   ├── 003_create_permissions.sql 🆕
    │   ├── 004_create_user_roles.sql  🆕
    │   └── 005_seed_defaults.sql      🆕
    └── seeds/
        ├── roles.js               🆕
        └── permissions.js         🆕
```

---

## 🚀 Cómo Adaptar a Nuevos Proyectos

### Paso 1: Instalar el Sistema Base
```bash
# Copiar carpeta del sistema de autenticación
cp -r sistema-autenticacion/ nuevo-proyecto/auth

# Instalar dependencias
cd nuevo-proyecto
npm install
```

### Paso 2: Configurar Variables de Entorno
```env
# Copiar .env.example
cp auth/.env.example .env

# Editar con credenciales del nuevo proyecto
DB_HOST=tu-host
DB_NAME=tu_database
DB_USER=tu_usuario
DB_PASSWORD=tu_password
```

### Paso 3: Ejecutar Migraciones
```bash
# Crear base de datos
mysql -u root -p -e "CREATE DATABASE tu_database"

# Ejecutar migraciones
mysql -u root -p tu_database < auth/database/migrations/001_create_users.sql
mysql -u root -p tu_database < auth/database/migrations/002_create_roles.sql
# ... etc
```

### Paso 4: Definir Recursos y Permisos del Proyecto
```javascript
// En tu proyecto: config/permissions.js
module.exports = {
  resources: {
    PRODUCTS: 'products',
    ORDERS: 'orders',
    INVOICES: 'invoices',
    CUSTOMERS: 'customers'
  },

  // Permisos específicos del proyecto
  projectPermissions: [
    { resource: 'products', action: 'create' },
    { resource: 'products', action: 'read' },
    { resource: 'products', action: 'update' },
    { resource: 'products', action: 'delete' },
    { resource: 'orders', action: 'create' },
    { resource: 'orders', action: 'process' },
    { resource: 'orders', action: 'cancel' },
    // ... más permisos
  ]
};
```

### Paso 5: Crear Roles del Proyecto
```javascript
// En tu proyecto: config/roles.js
module.exports = {
  projectRoles: [
    {
      name: 'Vendedor',
      slug: 'seller',
      permissions: [
        'products:read',
        'orders:create',
        'orders:read',
        'customers:read'
      ]
    },
    {
      name: 'Bodeguero',
      slug: 'warehouse',
      permissions: [
        'products:update',
        'orders:process',
        'inventory:manage'
      ]
    }
  ]
};
```

### Paso 6: Proteger Rutas
```javascript
// En tu proyecto
const auth = require('./auth/middleware/auth');

// Rutas protegidas
router.post('/products',
  auth.protect,
  auth.hasPermission('products:create'),
  createProduct
);
```

---

## 💡 Ventajas de Esta Arquitectura

### ✅ Reutilizable
- Sistema core no cambia entre proyectos
- Solo defines recursos y roles específicos

### ✅ Escalable
- Soporta millones de usuarios
- Índices optimizados en tablas
- Caché de permisos (Redis opcional)

### ✅ Flexible
- Roles dinámicos
- Permisos granulares
- Permisos temporales
- Permisos directos con deny/grant

### ✅ Seguro
- Evaluación de permisos en orden correcto
- Deny tiene prioridad sobre grant
- Auditoría completa

### ✅ Mantenible
- Código organizado
- Fácil de testear
- Documentado

---

## 📈 Próximas Mejoras

### Fase 1 (Actual)
- [x] Sistema básico de autenticación
- [ ] RBAC completo
- [ ] Middleware de autorización
- [ ] Auditoría básica

### Fase 2 (Futuro)
- [ ] Multi-tenancy (SaaS)
- [ ] Caché de permisos con Redis
- [ ] Rate limiting por rol
- [ ] 2FA (Two-Factor Authentication)
- [ ] OAuth2 / OpenID Connect
- [ ] API Keys

### Fase 3 (Avanzado)
- [ ] SSO (Single Sign-On)
- [ ] LDAP/Active Directory integration
- [ ] Permisos contextuales (por tiempo, ubicación, etc.)
- [ ] Delegación de permisos
- [ ] Workflows de aprobación

---

## 📚 Referencias

- [NIST RBAC Model](https://csrc.nist.gov/projects/role-based-access-control)
- [OWASP Authorization Cheat Sheet](https://cheatsheetseries.owasp.org/cheatsheets/Authorization_Cheat_Sheet.html)
- [JWT Best Practices](https://tools.ietf.org/html/rfc8725)
