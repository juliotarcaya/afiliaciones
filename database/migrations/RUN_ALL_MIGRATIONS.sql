-- ============================================
-- EJECUTAR TODAS LAS MIGRACIONES
-- ============================================
-- Este script ejecuta todas las migraciones en orden
-- Ejecutar desde MySQL Workbench o línea de comandos

-- IMPORTANTE: Ajusta estos valores según tu configuración
-- Base de datos
SET @DB_NAME = 'sistema_auth';

-- Crear base de datos si no existe
SET @create_db = CONCAT('CREATE DATABASE IF NOT EXISTS ', @DB_NAME,
  ' CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci');
PREPARE stmt FROM @create_db;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

-- Usar la base de datos
USE sistema_auth;

-- ============================================
-- MIGRACIÓN 001: Tabla users
-- ============================================
SOURCE 001_create_users_table.sql;

-- ============================================
-- MIGRACIÓN 002: Tabla tasks
-- ============================================
SOURCE 002_create_tasks_table.sql;

-- ============================================
-- MIGRACIÓN 003: Tabla refresh_tokens
-- ============================================
SOURCE 003_create_refresh_tokens_table.sql;

-- ============================================
-- MIGRACIÓN 004: Tabla audit_logs
-- ============================================
SOURCE 004_create_audit_log_table.sql;

-- ============================================
-- Verificar todas las tablas creadas
-- ============================================
SHOW TABLES;

SELECT
  TABLE_NAME,
  TABLE_ROWS,
  CREATE_TIME,
  TABLE_COMMENT
FROM information_schema.TABLES
WHERE TABLE_SCHEMA = 'sistema_auth'
ORDER BY TABLE_NAME;

SELECT '✅ Todas las migraciones ejecutadas exitosamente' AS resultado;
