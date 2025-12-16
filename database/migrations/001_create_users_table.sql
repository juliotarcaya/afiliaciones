-- ============================================
-- Migración 001: Crear tabla de usuarios
-- ============================================

-- Crear base de datos (ejecutar solo si no existe)
CREATE DATABASE IF NOT EXISTS sistema_auth
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE sistema_auth;

-- Eliminar tabla si existe (para desarrollo, comentar en producción)
DROP TABLE IF EXISTS users;

-- Crear tabla de usuarios
CREATE TABLE users (
  id CHAR(36) PRIMARY KEY DEFAULT (UUID()),
  name VARCHAR(100) NOT NULL,
  email VARCHAR(255) NOT NULL UNIQUE,
  password VARCHAR(255) NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

  -- Índices para optimizar búsquedas
  INDEX idx_email (email),
  INDEX idx_created_at (created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Comentarios de la tabla
ALTER TABLE users COMMENT = 'Tabla de usuarios del sistema de autenticación';

-- Verificar que la tabla se creó correctamente
SHOW CREATE TABLE users;
SELECT 'Tabla users creada exitosamente' AS mensaje;
