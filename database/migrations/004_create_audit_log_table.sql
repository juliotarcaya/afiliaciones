-- ============================================
-- Migración 004: Crear tabla de auditoría (opcional)
-- ============================================
-- Esta tabla registra eventos importantes del sistema
-- para seguridad y debugging

USE sistema_auth;

-- Eliminar tabla si existe (para desarrollo, comentar en producción)
DROP TABLE IF EXISTS audit_logs;

-- Crear tabla de logs de auditoría
CREATE TABLE audit_logs (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  user_id CHAR(36) NULL,
  action VARCHAR(100) NOT NULL,
  entity_type VARCHAR(50) NOT NULL,
  entity_id CHAR(36) NULL,
  ip_address VARCHAR(45) NULL,
  user_agent TEXT NULL,
  details JSON NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

  -- Llave foránea hacia users (NULL si es acción sin usuario)
  FOREIGN KEY (user_id) REFERENCES users(id)
    ON DELETE SET NULL
    ON UPDATE CASCADE,

  -- Índices
  INDEX idx_user_id (user_id),
  INDEX idx_action (action),
  INDEX idx_entity (entity_type, entity_id),
  INDEX idx_created_at (created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Comentarios de la tabla
ALTER TABLE audit_logs COMMENT = 'Registro de auditoría de acciones del sistema';

-- Verificar que la tabla se creó correctamente
SHOW CREATE TABLE audit_logs;
SELECT 'Tabla audit_logs creada exitosamente' AS mensaje;
