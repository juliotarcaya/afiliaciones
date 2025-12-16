-- ============================================
-- Migración 003: Crear tabla permissions
-- ============================================
-- Descripción: Permisos granulares del sistema
-- Fecha: 2025-12-14
-- ============================================

USE sistema_auth;

-- Crear tabla de permisos
CREATE TABLE IF NOT EXISTS permissions (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100) NOT NULL COMMENT 'Nombre descriptivo (ej: Crear Usuario)',
  slug VARCHAR(100) UNIQUE NOT NULL COMMENT 'Identificador único (ej: users:create)',
  resource VARCHAR(50) NOT NULL COMMENT 'Recurso al que aplica (ej: users, products)',
  action VARCHAR(50) NOT NULL COMMENT 'Acción permitida (ej: create, read, update, delete)',
  description TEXT COMMENT 'Descripción del permiso',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  UNIQUE KEY unique_permission (resource, action)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
COMMENT='Permisos granulares del sistema';

-- Crear índices
CREATE INDEX idx_permissions_slug ON permissions(slug);
CREATE INDEX idx_permissions_resource ON permissions(resource);
CREATE INDEX idx_permissions_action ON permissions(action);

SELECT '✅ Migración 003 completada: Tabla permissions creada' AS mensaje;
