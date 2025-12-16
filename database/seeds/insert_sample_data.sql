-- ============================================
-- SEEDS: Datos de prueba (opcional)
-- ============================================
-- Estos datos son solo para desarrollo/testing
-- NO ejecutar en producción

USE sistema_auth;

-- Limpiar datos existentes (CUIDADO: esto borra todo)
SET FOREIGN_KEY_CHECKS = 0;
TRUNCATE TABLE audit_logs;
TRUNCATE TABLE refresh_tokens;
TRUNCATE TABLE tasks;
TRUNCATE TABLE users;
SET FOREIGN_KEY_CHECKS = 1;

-- ============================================
-- Insertar usuarios de prueba
-- ============================================
-- NOTA: Las contraseñas están hasheadas con bcrypt (password123)
-- Hash generado: $2a$10$rN8oPYXqE3fQCQZKZq.KF.xGJC7fE8LzKqKvF0jVKZ9vXqKqC3kWu

INSERT INTO users (id, name, email, password) VALUES
  (
    '123e4567-e89b-12d3-a456-426614174000',
    'Admin User',
    'admin@example.com',
    '$2a$10$rN8oPYXqE3fQCQZKZq.KF.xGJC7fE8LzKqKvF0jVKZ9vXqKqC3kWu'
  ),
  (
    '223e4567-e89b-12d3-a456-426614174001',
    'Juan Pérez',
    'juan@example.com',
    '$2a$10$rN8oPYXqE3fQCQZKZq.KF.xGJC7fE8LzKqKvF0jVKZ9vXqKqC3kWu'
  ),
  (
    '323e4567-e89b-12d3-a456-426614174002',
    'María García',
    'maria@example.com',
    '$2a$10$rN8oPYXqE3fQCQZKZq.KF.xGJC7fE8LzKqKvF0jVKZ9vXqKqC3kWu'
  );

-- ============================================
-- Insertar tareas de prueba
-- ============================================
INSERT INTO tasks (id, user_id, title, description, completed, priority, due_date) VALUES
  -- Tareas de Juan
  (
    UUID(),
    '223e4567-e89b-12d3-a456-426614174001',
    'Completar documentación del proyecto',
    'Escribir la documentación completa de la API',
    FALSE,
    'high',
    DATE_ADD(CURDATE(), INTERVAL 3 DAY)
  ),
  (
    UUID(),
    '223e4567-e89b-12d3-a456-426614174001',
    'Revisar código del módulo de autenticación',
    'Code review del PR #123',
    FALSE,
    'medium',
    DATE_ADD(CURDATE(), INTERVAL 1 DAY)
  ),
  (
    UUID(),
    '223e4567-e89b-12d3-a456-426614174001',
    'Actualizar dependencias',
    'npm audit fix y actualizar paquetes',
    TRUE,
    'low',
    CURDATE()
  ),

  -- Tareas de María
  (
    UUID(),
    '323e4567-e89b-12d3-a456-426614174002',
    'Diseñar interfaz de usuario',
    'Crear mockups en Figma',
    FALSE,
    'high',
    DATE_ADD(CURDATE(), INTERVAL 5 DAY)
  ),
  (
    UUID(),
    '323e4567-e89b-12d3-a456-426614174002',
    'Implementar dashboard',
    'Dashboard con métricas principales',
    FALSE,
    'medium',
    DATE_ADD(CURDATE(), INTERVAL 7 DAY)
  );

-- ============================================
-- Insertar logs de auditoría de ejemplo
-- ============================================
INSERT INTO audit_logs (user_id, action, entity_type, entity_id, ip_address, details) VALUES
  (
    '223e4567-e89b-12d3-a456-426614174001',
    'user.login',
    'user',
    '223e4567-e89b-12d3-a456-426614174001',
    '192.168.1.100',
    JSON_OBJECT('success', true, 'method', 'password')
  ),
  (
    '323e4567-e89b-12d3-a456-426614174002',
    'user.register',
    'user',
    '323e4567-e89b-12d3-a456-426614174002',
    '192.168.1.101',
    JSON_OBJECT('success', true)
  ),
  (
    '223e4567-e89b-12d3-a456-426614174001',
    'task.create',
    'task',
    NULL,
    '192.168.1.100',
    JSON_OBJECT('title', 'Completar documentación del proyecto')
  );

-- ============================================
-- Verificar datos insertados
-- ============================================
SELECT '=== USUARIOS ===' AS '';
SELECT id, name, email, created_at FROM users;

SELECT '=== TAREAS ===' AS '';
SELECT
  t.id,
  u.name AS usuario,
  t.title,
  t.completed,
  t.priority,
  t.due_date
FROM tasks t
JOIN users u ON t.user_id = u.id
ORDER BY u.name, t.created_at;

SELECT '=== LOGS DE AUDITORÍA ===' AS '';
SELECT
  l.id,
  u.name AS usuario,
  l.action,
  l.entity_type,
  l.created_at
FROM audit_logs l
LEFT JOIN users u ON l.user_id = u.id
ORDER BY l.created_at DESC;

-- Estadísticas
SELECT
  '✅ Datos de prueba insertados exitosamente' AS resultado,
  (SELECT COUNT(*) FROM users) AS total_users,
  (SELECT COUNT(*) FROM tasks) AS total_tasks,
  (SELECT COUNT(*) FROM audit_logs) AS total_logs;
