-- ============================================
-- Seed 001: Datos iniciales de roles y permisos
-- ============================================
-- Descripción: Inserta roles y permisos por defecto del sistema
-- Fecha: 2025-12-14
-- ============================================

USE sistema_auth;

-- ============================================
-- ROLES DEL SISTEMA
-- ============================================

INSERT INTO roles (name, slug, description, is_system) VALUES
('Super Administrador', 'super_admin', 'Acceso total al sistema - No se puede eliminar', TRUE),
('Administrador', 'admin', 'Administrador del proyecto con permisos de gestión', TRUE),
('Gerente', 'manager', 'Gerente con permisos limitados de administración', FALSE),
('Usuario', 'user', 'Usuario estándar del sistema', TRUE),
('Invitado', 'guest', 'Usuario invitado con solo lectura', TRUE)
ON DUPLICATE KEY UPDATE
  name = VALUES(name),
  description = VALUES(description);

-- ============================================
-- PERMISOS BÁSICOS DEL SISTEMA
-- ============================================

-- Permisos de Usuarios
INSERT INTO permissions (name, slug, resource, action, description) VALUES
('Crear Usuarios', 'users:create', 'users', 'create', 'Permite crear nuevos usuarios en el sistema'),
('Ver Usuarios', 'users:read', 'users', 'read', 'Permite ver información de usuarios'),
('Listar Usuarios', 'users:list', 'users', 'list', 'Permite ver listado de usuarios'),
('Actualizar Usuarios', 'users:update', 'users', 'update', 'Permite editar información de usuarios'),
('Eliminar Usuarios', 'users:delete', 'users', 'delete', 'Permite eliminar usuarios del sistema'),
('Gestionar Usuarios', 'users:manage', 'users', 'manage', 'Acceso completo a gestión de usuarios')
ON DUPLICATE KEY UPDATE
  name = VALUES(name),
  description = VALUES(description);

-- Permisos de Roles
INSERT INTO permissions (name, slug, resource, action, description) VALUES
('Crear Roles', 'roles:create', 'roles', 'create', 'Permite crear nuevos roles'),
('Ver Roles', 'roles:read', 'roles', 'read', 'Permite ver información de roles'),
('Listar Roles', 'roles:list', 'roles', 'list', 'Permite ver listado de roles'),
('Actualizar Roles', 'roles:update', 'roles', 'update', 'Permite editar roles existentes'),
('Eliminar Roles', 'roles:delete', 'roles', 'delete', 'Permite eliminar roles (excepto system roles)'),
('Asignar Roles', 'roles:assign', 'roles', 'assign', 'Permite asignar roles a usuarios'),
('Gestionar Roles', 'roles:manage', 'roles', 'manage', 'Acceso completo a gestión de roles')
ON DUPLICATE KEY UPDATE
  name = VALUES(name),
  description = VALUES(description);

-- Permisos de Permisos
INSERT INTO permissions (name, slug, resource, action, description) VALUES
('Crear Permisos', 'permissions:create', 'permissions', 'create', 'Permite crear nuevos permisos'),
('Ver Permisos', 'permissions:read', 'permissions', 'read', 'Permite ver información de permisos'),
('Listar Permisos', 'permissions:list', 'permissions', 'list', 'Permite ver listado de permisos'),
('Actualizar Permisos', 'permissions:update', 'permissions', 'update', 'Permite editar permisos'),
('Eliminar Permisos', 'permissions:delete', 'permissions', 'delete', 'Permite eliminar permisos'),
('Asignar Permisos', 'permissions:assign', 'permissions', 'assign', 'Permite asignar permisos a roles/usuarios'),
('Gestionar Permisos', 'permissions:manage', 'permissions', 'manage', 'Acceso completo a gestión de permisos')
ON DUPLICATE KEY UPDATE
  name = VALUES(name),
  description = VALUES(description);

-- Permisos de Configuración
INSERT INTO permissions (name, slug, resource, action, description) VALUES
('Ver Configuración', 'settings:read', 'settings', 'read', 'Permite ver configuración del sistema'),
('Actualizar Configuración', 'settings:update', 'settings', 'update', 'Permite modificar configuración del sistema'),
('Gestionar Configuración', 'settings:manage', 'settings', 'manage', 'Acceso completo a configuración')
ON DUPLICATE KEY UPDATE
  name = VALUES(name),
  description = VALUES(description);

-- Permisos de Auditoría
INSERT INTO permissions (name, slug, resource, action, description) VALUES
('Ver Logs de Auditoría', 'audit_logs:read', 'audit_logs', 'read', 'Permite ver logs de auditoría del sistema'),
('Listar Logs de Auditoría', 'audit_logs:list', 'audit_logs', 'list', 'Permite ver listado de logs'),
('Exportar Logs', 'audit_logs:export', 'audit_logs', 'export', 'Permite exportar logs de auditoría')
ON DUPLICATE KEY UPDATE
  name = VALUES(name),
  description = VALUES(description);

-- ============================================
-- ASIGNACIÓN DE PERMISOS A ROLES
-- ============================================

-- Super Admin (acceso total - se maneja en código con wildcard *:*)
-- No necesita permisos explícitos porque tiene acceso a todo

-- Admin (gestión completa del sistema)
INSERT INTO role_permissions (role_id, permission_id)
SELECT r.id, p.id
FROM roles r
CROSS JOIN permissions p
WHERE r.slug = 'admin'
  AND p.slug IN (
    'users:manage',
    'roles:read', 'roles:list', 'roles:assign',
    'permissions:read', 'permissions:list',
    'settings:read', 'settings:update',
    'audit_logs:read', 'audit_logs:list'
  )
ON DUPLICATE KEY UPDATE role_id = role_id;

-- Manager (permisos limitados)
INSERT INTO role_permissions (role_id, permission_id)
SELECT r.id, p.id
FROM roles r
CROSS JOIN permissions p
WHERE r.slug = 'manager'
  AND p.slug IN (
    'users:read', 'users:list', 'users:update',
    'roles:read', 'roles:list',
    'settings:read'
  )
ON DUPLICATE KEY UPDATE role_id = role_id;

-- User (permisos básicos)
INSERT INTO role_permissions (role_id, permission_id)
SELECT r.id, p.id
FROM roles r
CROSS JOIN permissions p
WHERE r.slug = 'user'
  AND p.slug IN (
    'users:read'  -- Solo puede ver su propio perfil
  )
ON DUPLICATE KEY UPDATE role_id = role_id;

-- Guest (solo lectura)
INSERT INTO role_permissions (role_id, permission_id)
SELECT r.id, p.id
FROM roles r
CROSS JOIN permissions p
WHERE r.slug = 'guest'
  AND p.resource IN ('users', 'settings')  -- Solo lectura de usuarios y configuración
  AND p.action = 'read'
ON DUPLICATE KEY UPDATE role_id = role_id;

-- ============================================
-- RESUMEN
-- ============================================

SELECT
  '✅ Seed completado exitosamente' AS estado,
  (SELECT COUNT(*) FROM roles) AS total_roles,
  (SELECT COUNT(*) FROM permissions) AS total_permisos,
  (SELECT COUNT(*) FROM role_permissions) AS total_asignaciones;

-- Ver roles creados
SELECT
  '📋 Roles del Sistema' AS titulo,
  id,
  name,
  slug,
  CASE WHEN is_system THEN 'Sí' ELSE 'No' END AS sistema,
  (SELECT COUNT(*) FROM role_permissions WHERE role_id = roles.id) AS permisos_asignados
FROM roles
ORDER BY is_system DESC, id;

-- Ver permisos por recurso
SELECT
  '🔐 Permisos por Recurso' AS titulo,
  resource AS recurso,
  COUNT(*) AS total_permisos
FROM permissions
GROUP BY resource
ORDER BY resource;
