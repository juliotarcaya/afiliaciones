-- ============================================
-- Migración 002: Crear tabla de tareas (ejemplo)
-- ============================================

USE sistema_auth;

-- Eliminar tabla si existe (para desarrollo, comentar en producción)
DROP TABLE IF EXISTS tasks;

-- Crear tabla de tareas
CREATE TABLE tasks (
  id CHAR(36) PRIMARY KEY DEFAULT (UUID()),
  user_id CHAR(36) NOT NULL,
  title VARCHAR(200) NOT NULL,
  description TEXT,
  completed BOOLEAN DEFAULT FALSE,
  due_date DATE NULL,
  priority ENUM('low', 'medium', 'high') DEFAULT 'medium',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

  -- Llave foránea hacia users
  FOREIGN KEY (user_id) REFERENCES users(id)
    ON DELETE CASCADE
    ON UPDATE CASCADE,

  -- Índices para optimizar búsquedas
  INDEX idx_user_id (user_id),
  INDEX idx_completed (completed),
  INDEX idx_created_at (created_at),
  INDEX idx_due_date (due_date)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Comentarios de la tabla
ALTER TABLE tasks COMMENT = 'Tabla de tareas asociadas a usuarios';

-- Verificar que la tabla se creó correctamente
SHOW CREATE TABLE tasks;
SELECT 'Tabla tasks creada exitosamente' AS mensaje;
