-- ============================================
-- Migración 001: Actualizar tabla users
-- ============================================
-- Descripción: Agrega campos adicionales para sistema empresarial
-- Fecha: 2025-12-14
-- ============================================

USE sistema_auth;

-- Agregar columnas adicionales a users
ALTER TABLE users
ADD COLUMN IF NOT EXISTS is_active BOOLEAN DEFAULT TRUE COMMENT 'Usuario activo/inactivo',
ADD COLUMN IF NOT EXISTS email_verified BOOLEAN DEFAULT FALSE COMMENT 'Email verificado',
ADD COLUMN IF NOT EXISTS email_verified_at TIMESTAMP NULL COMMENT 'Fecha de verificación de email',
ADD COLUMN IF NOT EXISTS last_login TIMESTAMP NULL COMMENT 'Último inicio de sesión',
ADD COLUMN IF NOT EXISTS failed_login_attempts INT DEFAULT 0 COMMENT 'Intentos de login fallidos',
ADD COLUMN IF NOT EXISTS locked_until TIMESTAMP NULL COMMENT 'Cuenta bloqueada hasta',
ADD COLUMN IF NOT EXISTS password_changed_at TIMESTAMP NULL COMMENT 'Última vez que cambió la contraseña';

-- Crear índices para optimizar queries
CREATE INDEX IF NOT EXISTS idx_users_email ON users(email);
CREATE INDEX IF NOT EXISTS idx_users_is_active ON users(is_active);
CREATE INDEX IF NOT EXISTS idx_users_email_verified ON users(email_verified);
CREATE INDEX IF NOT EXISTS idx_users_created_at ON users(created_at);

-- Insertar comentarios en la tabla
ALTER TABLE users COMMENT = 'Tabla principal de usuarios del sistema';

SELECT '✅ Migración 001 completada: Tabla users actualizada' AS mensaje;
