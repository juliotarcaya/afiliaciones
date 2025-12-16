-- ============================================
-- Migración 002: Crear tabla roles
-- ============================================
-- Descripción: Sistema de roles para RBAC
-- Fecha: 2025-12-14
-- ============================================

USE sistema_auth;

-- Crear tabla de roles
CREATE TABLE IF NOT EXISTS roles (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(50) NOT NULL COMMENT 'Nombre del rol (ej: Administrador)',
  slug VARCHAR(50) UNIQUE NOT NULL COMMENT 'Identificador único (ej: admin)',
  description TEXT COMMENT 'Descripción del rol',
  is_system BOOLEAN DEFAULT FALSE COMMENT 'Rol del sistema (no se puede eliminar)',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
COMMENT='Roles del sistema para control de acceso';

-- Crear índices
CREATE INDEX idx_roles_slug ON roles(slug);
CREATE INDEX idx_roles_is_system ON roles(is_system);

SELECT '✅ Migración 002 completada: Tabla roles creada' AS mensaje;
