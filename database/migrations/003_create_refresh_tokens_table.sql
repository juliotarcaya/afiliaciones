-- ============================================
-- Migración 003: Crear tabla de refresh tokens
-- ============================================
-- Esta tabla permite implementar refresh tokens
-- para mantener sesiones de larga duración de forma segura

USE sistema_auth;

-- Eliminar tabla si existe (para desarrollo, comentar en producción)
DROP TABLE IF EXISTS refresh_tokens;

-- Crear tabla de refresh tokens
CREATE TABLE refresh_tokens (
  id CHAR(36) PRIMARY KEY DEFAULT (UUID()),
  user_id CHAR(36) NOT NULL,
  token VARCHAR(500) NOT NULL UNIQUE,
  expires_at TIMESTAMP NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  revoked_at TIMESTAMP NULL DEFAULT NULL,

  -- Llave foránea hacia users
  FOREIGN KEY (user_id) REFERENCES users(id)
    ON DELETE CASCADE
    ON UPDATE CASCADE,

  -- Índices
  INDEX idx_user_id (user_id),
  INDEX idx_token (token),
  INDEX idx_expires_at (expires_at),
  INDEX idx_revoked_at (revoked_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Comentarios de la tabla
ALTER TABLE refresh_tokens COMMENT = 'Tokens de refresco para sesiones de larga duración';

-- Verificar que la tabla se creó correctamente
SHOW CREATE TABLE refresh_tokens;
SELECT 'Tabla refresh_tokens creada exitosamente' AS mensaje;
