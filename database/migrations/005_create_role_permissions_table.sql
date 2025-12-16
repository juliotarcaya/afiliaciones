-- ============================================
-- Migración 005: Crear tabla role_permissions
-- ============================================
-- Descripción: Relación many-to-many entre roles y permisos
-- Fecha: 2025-12-14
-- ============================================

USE sistema_auth;

-- Crear tabla de relación role_permissions
CREATE TABLE IF NOT EXISTS role_permissions (
  id INT AUTO_INCREMENT PRIMARY KEY,
  role_id INT NOT NULL COMMENT 'ID del rol',
  permission_id INT NOT NULL COMMENT 'ID del permiso',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (role_id) REFERENCES roles(id) ON DELETE CASCADE,
  FOREIGN KEY (permission_id) REFERENCES permissions(id) ON DELETE CASCADE,
  UNIQUE KEY unique_role_permission (role_id, permission_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
COMMENT='Asignación de permisos a roles';

-- Crear índices
CREATE INDEX idx_role_permissions_role_id ON role_permissions(role_id);
CREATE INDEX idx_role_permissions_permission_id ON role_permissions(permission_id);

SELECT '✅ Migración 005 completada: Tabla role_permissions creada' AS mensaje;
