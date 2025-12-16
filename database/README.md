# 🗄️ Database Migrations

## 📋 Descripción

Este directorio contiene las migraciones SQL para el sistema de autenticación empresarial con RBAC (Role-Based Access Control).

## 📁 Estructura

```
database/
├── migrations/
│   ├── 001_update_users_table.sql           # Actualiza tabla users
│   ├── 002_create_roles_table.sql           # Crea tabla roles
│   ├── 003_create_permissions_table.sql     # Crea tabla permissions
│   ├── 004_create_user_roles_table.sql      # Relación users ← → roles
│   ├── 005_create_role_permissions_table.sql # Relación roles ← → permissions
│   └── 006_create_user_permissions_table.sql # Permisos directos a usuarios
└── seeds/
    └── 001_seed_roles_and_permissions.sql   # Datos iniciales
```

## 🚀 Cómo Ejecutar las Migraciones

### Opción 1: Desde MySQL Workbench (Recomendado)

1. **Abrir MySQL Workbench**
2. **Conectarse a tu base de datos AWS RDS**
   - Host: `afiliaciones.c94a8ui2g9iq.us-east-2.rds.amazonaws.com`
   - Puerto: `3306`
   - Usuario: `jctperico`

3. **Ejecutar cada migración EN ORDEN**:

```sql
-- 1. Actualizar users
USE sistema_auth;
SOURCE D:/pj2026/sistemaAutenticacion/database/migrations/001_update_users_table.sql;

-- 2. Crear roles
SOURCE D:/pj2026/sistemaAutenticacion/database/migrations/002_create_roles_table.sql;

-- 3. Crear permissions
SOURCE D:/pj2026/sistemaAutenticacion/database/migrations/003_create_permissions_table.sql;

-- 4. Crear user_roles
SOURCE D:/pj2026/sistemaAutenticacion/database/migrations/004_create_user_roles_table.sql;

-- 5. Crear role_permissions
SOURCE D:/pj2026/sistemaAutenticacion/database/migrations/005_create_role_permissions_table.sql;

-- 6. Crear user_permissions
SOURCE D:/pj2026/sistemaAutenticacion/database/migrations/006_create_user_permissions_table.sql;

-- 7. Insertar datos iniciales
SOURCE D:/pj2026/sistemaAutenticacion/database/seeds/001_seed_roles_and_permissions.sql;
```

### Opción 2: Desde Línea de Comandos

```bash
# Navegar al directorio de migraciones
cd d:\pj2026\sistemaAutenticacion\database\migrations

# Conectar a MySQL y ejecutar cada migración
mysql -h afiliaciones.c94a8ui2g9iq.us-east-2.rds.amazonaws.com \
      -u jctperico \
      -p \
      sistema_auth < 001_update_users_table.sql

mysql -h afiliaciones.c94a8ui2g9iq.us-east-2.rds.amazonaws.com \
      -u jctperico \
      -p \
      sistema_auth < 002_create_roles_table.sql

mysql -h afiliaciones.c94a8ui2g9iq.us-east-2.rds.amazonaws.com \
      -u jctperico \
      -p \
      sistema_auth < 003_create_permissions_table.sql

mysql -h afiliaciones.c94a8ui2g9iq.us-east-2.rds.amazonaws.com \
      -u jctperico \
      -p \
      sistema_auth < 004_create_user_roles_table.sql

mysql -h afiliaciones.c94a8ui2g9iq.us-east-2.rds.amazonaws.com \
      -u jctperico \
      -p \
      sistema_auth < 005_create_role_permissions_table.sql

mysql -h afiliaciones.c94a8ui2g9iq.us-east-2.rds.amazonaws.com \
      -u jctperico \
      -p \
      sistema_auth < 006_create_user_permissions_table.sql

# Ejecutar seeds
cd ../seeds
mysql -h afiliaciones.c94a8ui2g9iq.us-east-2.rds.amazonaws.com \
      -u jctperico \
      -p \
      sistema_auth < 001_seed_roles_and_permissions.sql
```

### Opción 3: Script PowerShell (Windows)

Créalo como `run-migrations.ps1`:

```powershell
$host = "afiliaciones.c94a8ui2g9iq.us-east-2.rds.amazonaws.com"
$user = "jctperico"
$db = "sistema_auth"

Write-Host "🔍 Ejecutando migraciones..." -ForegroundColor Cyan

# Migraciones
$migrations = @(
    "001_update_users_table.sql",
    "002_create_roles_table.sql",
    "003_create_permissions_table.sql",
    "004_create_user_roles_table.sql",
    "005_create_role_permissions_table.sql",
    "006_create_user_permissions_table.sql"
)

foreach ($migration in $migrations) {
    Write-Host "📝 Ejecutando $migration..." -ForegroundColor Yellow
    Get-Content "migrations\$migration" | mysql -h $host -u $user -p $db
}

# Seeds
Write-Host "🌱 Ejecutando seeds..." -ForegroundColor Green
Get-Content "seeds\001_seed_roles_and_permissions.sql" | mysql -h $host -u $user -p $db

Write-Host "✅ Migraciones completadas!" -ForegroundColor Green
```

Ejecutar:
```powershell
cd d:\pj2026\sistemaAutenticacion\database
.\run-migrations.ps1
```

## ✅ Verificar Migraciones

Después de ejecutar las migraciones, verifica que todo esté correcto:

```sql
USE sistema_auth;

-- Ver todas las tablas
SHOW TABLES;

-- Ver estructura de cada tabla
DESCRIBE users;
DESCRIBE roles;
DESCRIBE permissions;
DESCRIBE user_roles;
DESCRIBE role_permissions;
DESCRIBE user_permissions;

-- Verificar roles creados
SELECT * FROM roles;

-- Verificar permisos creados
SELECT resource, COUNT(*) as total
FROM permissions
GROUP BY resource;

-- Verificar asignación de permisos a roles
SELECT
  r.name as rol,
  COUNT(rp.permission_id) as total_permisos
FROM roles r
LEFT JOIN role_permissions rp ON r.id = rp.role_id
GROUP BY r.id, r.name;
```

## 📊 Resultado Esperado

Después de ejecutar todas las migraciones y seeds deberías tener:

### Tablas Creadas
- ✅ `users` (actualizada con nuevos campos)
- ✅ `roles` (5 roles del sistema)
- ✅ `permissions` (26 permisos base)
- ✅ `user_roles` (relación many-to-many)
- ✅ `role_permissions` (permisos asignados a roles)
- ✅ `user_permissions` (permisos directos)
- ✅ `tasks` (ya existente)
- ✅ `refresh_tokens` (ya existente)
- ✅ `audit_logs` (ya existente)

### Roles Creados
| ID | Nombre | Slug | Sistema | Permisos |
|----|--------|------|---------|----------|
| 1 | Super Administrador | super_admin | Sí | Todos (*:*) |
| 2 | Administrador | admin | Sí | ~15 permisos |
| 3 | Gerente | manager | No | ~6 permisos |
| 4 | Usuario | user | Sí | ~1 permiso |
| 5 | Invitado | guest | Sí | Solo lectura |

### Permisos Creados
- **users**: 6 permisos (create, read, list, update, delete, manage)
- **roles**: 7 permisos (create, read, list, update, delete, assign, manage)
- **permissions**: 7 permisos (create, read, list, update, delete, assign, manage)
- **settings**: 3 permisos (read, update, manage)
- **audit_logs**: 3 permisos (read, list, export)

## 🔄 Rollback (Revertir Migraciones)

Si necesitas revertir las migraciones:

```sql
USE sistema_auth;

-- CUIDADO: Esto eliminará todas las tablas de RBAC
DROP TABLE IF EXISTS user_permissions;
DROP TABLE IF EXISTS role_permissions;
DROP TABLE IF EXISTS user_roles;
DROP TABLE IF EXISTS permissions;
DROP TABLE IF EXISTS roles;

-- Revertir cambios en users
ALTER TABLE users
DROP COLUMN IF EXISTS is_active,
DROP COLUMN IF EXISTS email_verified,
DROP COLUMN IF EXISTS email_verified_at,
DROP COLUMN IF EXISTS last_login,
DROP COLUMN IF EXISTS failed_login_attempts,
DROP COLUMN IF EXISTS locked_until,
DROP COLUMN IF EXISTS password_changed_at;
```

## 📝 Notas Importantes

1. **Orden de Ejecución**: Las migraciones DEBEN ejecutarse en orden debido a las foreign keys
2. **Backup**: Siempre haz backup antes de ejecutar migraciones en producción
3. **Idempotencia**: Los scripts usan `IF NOT EXISTS` y `ON DUPLICATE KEY UPDATE` para ser idempotentes
4. **Roles del Sistema**: Los roles con `is_system = TRUE` no pueden eliminarse
5. **Super Admin**: El rol `super_admin` tiene acceso a TODO (wildcard *:*)

## 🐛 Troubleshooting

### Error: "Table already exists"
- Esto es normal si ya ejecutaste la migración antes
- Los scripts están diseñados para ser idempotentes

### Error: "Foreign key constraint fails"
- Verifica que ejecutaste las migraciones en el orden correcto
- La tabla referenciada debe existir antes de crear la foreign key

### Error: "Access denied"
- Verifica las credenciales en `.env`
- Asegúrate de tener permisos para crear tablas

### Error: "Unknown database"
- La base de datos `sistema_auth` debe existir primero
- Créala con: `CREATE DATABASE sistema_auth;`

## 📚 Referencias

- [Documentación de Arquitectura](../ARCHITECTURE.md)
- [Guía de Deployment](../DEPLOYMENT_SUCCESS.md)
- [NIST RBAC Model](https://csrc.nist.gov/projects/role-based-access-control)
