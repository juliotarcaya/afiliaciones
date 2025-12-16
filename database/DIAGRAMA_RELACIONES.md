# 📊 Diagrama de Relaciones de Base de Datos

## Esquema de Tablas

```
┌─────────────────────────────────────┐
│           USERS                     │
├─────────────────────────────────────┤
│ PK  id            CHAR(36)          │
│     name          VARCHAR(100)      │
│ UQ  email         VARCHAR(255)      │
│     password      VARCHAR(255)      │
│     created_at    TIMESTAMP         │
│     updated_at    TIMESTAMP         │
└─────────────────────────────────────┘
           │
           │ 1
           │
           │ *
┌──────────┴──────────────────────────┐
│           TASKS                     │
├─────────────────────────────────────┤
│ PK  id            CHAR(36)          │
│ FK  user_id       CHAR(36)          │
│     title         VARCHAR(200)      │
│     description   TEXT              │
│     completed     BOOLEAN           │
│     due_date      DATE              │
│     priority      ENUM              │
│     created_at    TIMESTAMP         │
│     updated_at    TIMESTAMP         │
└─────────────────────────────────────┘

           ┌ USERS ┐
           │   1   │
           │       │
           │   *   │
┌──────────┴──────────────────────────┐
│      REFRESH_TOKENS                 │
├─────────────────────────────────────┤
│ PK  id            CHAR(36)          │
│ FK  user_id       CHAR(36)          │
│ UQ  token         VARCHAR(500)      │
│     expires_at    TIMESTAMP         │
│     created_at    TIMESTAMP         │
│     revoked_at    TIMESTAMP         │
└─────────────────────────────────────┘

           ┌ USERS ┐
           │   1   │
           │       │
           │   *   │
┌──────────┴──────────────────────────┐
│       AUDIT_LOGS                    │
├─────────────────────────────────────┤
│ PK  id            BIGINT            │
│ FK  user_id       CHAR(36)          │
│     action        VARCHAR(100)      │
│     entity_type   VARCHAR(50)       │
│     entity_id     CHAR(36)          │
│     ip_address    VARCHAR(45)       │
│     user_agent    TEXT              │
│     details       JSON              │
│     created_at    TIMESTAMP         │
└─────────────────────────────────────┘
```

---

## Relaciones

### 1. **users → tasks** (1:N)
- Un usuario puede tener **muchas tareas**
- Una tarea pertenece a **un solo usuario**
- **ON DELETE CASCADE**: Si se elimina un usuario, se eliminan todas sus tareas
- **ON UPDATE CASCADE**: Si se actualiza el ID del usuario, se actualiza en las tareas

### 2. **users → refresh_tokens** (1:N)
- Un usuario puede tener **múltiples refresh tokens**
- Un refresh token pertenece a **un solo usuario**
- **ON DELETE CASCADE**: Si se elimina un usuario, se eliminan todos sus tokens
- **ON UPDATE CASCADE**: Si se actualiza el ID del usuario, se actualiza en los tokens

### 3. **users → audit_logs** (1:N)
- Un usuario puede tener **muchos logs de auditoría**
- Un log de auditoría puede estar asociado a **un usuario o a ninguno** (nullable)
- **ON DELETE SET NULL**: Si se elimina un usuario, los logs se mantienen pero user_id se pone en NULL
- **ON UPDATE CASCADE**: Si se actualiza el ID del usuario, se actualiza en los logs

---

## Índices

### Tabla: users
- `PRIMARY KEY (id)` - Búsqueda por ID
- `UNIQUE INDEX (email)` - Email único, búsqueda por email
- `INDEX (created_at)` - Ordenamiento por fecha de creación

### Tabla: tasks
- `PRIMARY KEY (id)` - Búsqueda por ID
- `INDEX (user_id)` - Búsqueda de tareas por usuario
- `INDEX (completed)` - Filtrado por estado
- `INDEX (created_at)` - Ordenamiento por fecha
- `INDEX (due_date)` - Búsqueda por fecha límite

### Tabla: refresh_tokens
- `PRIMARY KEY (id)` - Búsqueda por ID
- `UNIQUE INDEX (token)` - Token único, búsqueda por token
- `INDEX (user_id)` - Búsqueda de tokens por usuario
- `INDEX (expires_at)` - Limpieza de tokens expirados
- `INDEX (revoked_at)` - Filtrado de tokens revocados

### Tabla: audit_logs
- `PRIMARY KEY (id)` - Búsqueda por ID
- `INDEX (user_id)` - Búsqueda de logs por usuario
- `INDEX (action)` - Filtrado por tipo de acción
- `INDEX (entity_type, entity_id)` - Búsqueda de logs por entidad
- `INDEX (created_at)` - Ordenamiento por fecha

---

## Tipos de Datos

### ID (Primary Keys)
- **CHAR(36)**: UUID v4 generado por MySQL `UUID()`
- Ejemplo: `123e4567-e89b-12d3-a456-426614174000`
- Ventajas: Únicos globalmente, no secuenciales (más seguro)

### Timestamps
- **TIMESTAMP**: Auto-actualizado con `DEFAULT CURRENT_TIMESTAMP`
- `created_at`: Se establece al crear
- `updated_at`: Se actualiza automáticamente al modificar

### ENUM
- **priority**: `'low'`, `'medium'`, `'high'`
- Validación a nivel de base de datos

### JSON
- **details**: Almacenamiento flexible de datos adicionales
- Soporta consultas JSON en MySQL 5.7+

---

## Queries Comunes

### Obtener todas las tareas de un usuario
```sql
SELECT * FROM tasks
WHERE user_id = '123e4567-e89b-12d3-a456-426614174000'
ORDER BY created_at DESC;
```

### Obtener tareas pendientes con usuario
```sql
SELECT
  u.name AS usuario,
  t.title,
  t.due_date,
  t.priority
FROM tasks t
JOIN users u ON t.user_id = u.id
WHERE t.completed = FALSE
  AND t.due_date >= CURDATE()
ORDER BY t.due_date ASC, t.priority DESC;
```

### Verificar tokens activos de un usuario
```sql
SELECT * FROM refresh_tokens
WHERE user_id = '123e4567-e89b-12d3-a456-426614174000'
  AND expires_at > NOW()
  AND revoked_at IS NULL;
```

### Logs de un usuario en las últimas 24 horas
```sql
SELECT
  action,
  entity_type,
  ip_address,
  created_at
FROM audit_logs
WHERE user_id = '123e4567-e89b-12d3-a456-426614174000'
  AND created_at >= DATE_SUB(NOW(), INTERVAL 24 HOUR)
ORDER BY created_at DESC;
```

### Estadísticas de tareas por usuario
```sql
SELECT
  u.name,
  COUNT(t.id) AS total_tareas,
  SUM(CASE WHEN t.completed THEN 1 ELSE 0 END) AS completadas,
  SUM(CASE WHEN t.completed THEN 0 ELSE 1 END) AS pendientes
FROM users u
LEFT JOIN tasks t ON u.id = t.user_id
GROUP BY u.id, u.name;
```

---

## Mantenimiento

### Limpiar tokens expirados (ejecutar periódicamente)
```sql
DELETE FROM refresh_tokens
WHERE expires_at < NOW();
```

### Limpiar logs antiguos (más de 90 días)
```sql
DELETE FROM audit_logs
WHERE created_at < DATE_SUB(NOW(), INTERVAL 90 DAY);
```

---

## Características de Seguridad

- ✅ **UUIDs**: No secuenciales, dificulta enumeración
- ✅ **Foreign Keys**: Integridad referencial garantizada
- ✅ **Cascadas**: Eliminación automática de datos relacionados
- ✅ **Índices**: Optimización de consultas frecuentes
- ✅ **Constraints**: Email único, passwords requeridos
- ✅ **UTF8MB4**: Soporte completo de caracteres Unicode (incluye emojis)
