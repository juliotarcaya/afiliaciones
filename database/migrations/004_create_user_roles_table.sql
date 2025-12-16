-- ============================================
-- Migración 004: Crear tabla user_roles
-- ============================================
-- Descripción: Relación many-to-many entre users y roles
-- Fecha: 2025-12-14
-- ============================================

USE sistema_auth;

-- Crear tabla de relación user_roles
CREATE TABLE IF NOT EXISTS user_roles (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id CHAR(36) NOT NULL COMMENT 'ID del usuario',
  role_id INT NOT NULL COMMENT 'ID del rol',
  granted_by CHAR(36) COMMENT 'Usuario que asignó el rol',
  granted_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT 'Fecha de asignación',
  expires_at TIMESTAMP NULL COMMENT 'Fecha de expiración (para roles temporales)',
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
  FOREIGN KEY (role_id) REFERENCES roles(id) ON DELETE CASCADE,
  FOREIGN KEY (granted_by) REFERENCES users(id) ON DELETE SET NULL,
  UNIQUE KEY unique_user_role (user_id, role_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
COMMENT='Asignación de roles a usuarios';

-- Crear índices para optimizar queries
CREATE INDEX idx_user_roles_user_id ON user_roles(user_id);
CREATE INDEX idx_user_roles_role_id ON user_roles(role_id);
CREATE INDEX idx_user_roles_expires_at ON user_roles(expires_at);

SELECT '✅ Migración 004 completada: Tabla user_roles creada' AS mensaje;
