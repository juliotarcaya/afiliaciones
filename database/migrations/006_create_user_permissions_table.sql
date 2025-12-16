-- ============================================
-- Migración 006: Crear tabla user_permissions
-- ============================================
-- Descripción: Permisos directos asignados a usuarios (sobrescriben roles)
-- Fecha: 2025-12-14
-- ============================================

USE sistema_auth;

-- Crear tabla de permisos directos a usuarios
CREATE TABLE IF NOT EXISTS user_permissions (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id CHAR(36) NOT NULL COMMENT 'ID del usuario',
  permission_id INT NOT NULL COMMENT 'ID del permiso',
  type ENUM('grant', 'deny') DEFAULT 'grant' COMMENT 'Conceder o denegar permiso',
  granted_by CHAR(36) COMMENT 'Usuario que asignó el permiso',
  granted_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT 'Fecha de asignación',
  expires_at TIMESTAMP NULL COMMENT 'Fecha de expiración (opcional)',
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
  FOREIGN KEY (permission_id) REFERENCES permissions(id) ON DELETE CASCADE,
  FOREIGN KEY (granted_by) REFERENCES users(id) ON DELETE SET NULL,
  UNIQUE KEY unique_user_permission (user_id, permission_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
COMMENT='Permisos directos asignados a usuarios';

-- Crear índices
CREATE INDEX idx_user_permissions_user_id ON user_permissions(user_id);
CREATE INDEX idx_user_permissions_permission_id ON user_permissions(permission_id);
CREATE INDEX idx_user_permissions_type ON user_permissions(type);
CREATE INDEX idx_user_permissions_expires_at ON user_permissions(expires_at);

SELECT '✅ Migración 006 completada: Tabla user_permissions creada' AS mensaje;
