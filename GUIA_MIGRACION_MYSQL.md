# 🔄 Guía Completa de Migración a MySQL

## 📋 Resumen

Esta guía te llevará paso a paso para migrar tu sistema de autenticación desde **almacenamiento en memoria** a **MySQL**.

**Tiempo estimado:** 30-45 minutos

---

## ✅ Requisitos Previos

### 1. Tener MySQL Instalado

**Windows:**
- Descarga: https://dev.mysql.com/downloads/mysql/
- O usa XAMPP: https://www.apachefriends.org/

**Mac:**
```bash
brew install mysql
brew services start mysql
```

**Linux:**
```bash
sudo apt-get install mysql-server
sudo systemctl start mysql
```

### 2. Verificar que MySQL está corriendo

```bash
mysql --version
```

Deberías ver algo como: `mysql  Ver 8.0.xx`

---

## 🚀 PASO 1: Configurar MySQL

### Opción A: Línea de Comandos

```bash
# Conectar a MySQL
mysql -u root -p

# Crear base de datos
CREATE DATABASE sistema_auth CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

# Verificar
SHOW DATABASES;

# Salir
EXIT;
```

### Opción B: MySQL Workbench (Más Fácil)

1. Abre MySQL Workbench
2. Conecta a tu servidor local
3. Click en "Create Schema" (ícono de base de datos)
4. Nombre: `sistema_auth`
5. Charset: `utf8mb4`
6. Collation: `utf8mb4_unicode_ci`
7. Click "Apply"

---

## 🗃️ PASO 2: Ejecutar Migraciones

### Opción A: Desde MySQL Workbench (Recomendado)

1. Abre MySQL Workbench
2. Conecta a tu servidor
3. Selecciona la base de datos `sistema_auth`
4. Abre cada archivo de migración y ejecútalo:

   **En orden:**
   - `database/migrations/001_create_users_table.sql`
   - `database/migrations/002_create_tasks_table.sql`
   - `database/migrations/003_create_refresh_tokens_table.sql`
   - `database/migrations/004_create_audit_log_table.sql`

5. Verifica que se crearon las tablas:
   ```sql
   SHOW TABLES;
   ```

### Opción B: Desde Línea de Comandos

```bash
# Navegar a la carpeta del proyecto
cd D:\pj2026\sistemaAutenticacion

# Ejecutar cada migración
mysql -u root -p sistema_auth < database/migrations/001_create_users_table.sql
mysql -u root -p sistema_auth < database/migrations/002_create_tasks_table.sql
mysql -u root -p sistema_auth < database/migrations/003_create_refresh_tokens_table.sql
mysql -u root -p sistema_auth < database/migrations/004_create_audit_log_table.sql

# Verificar tablas
mysql -u root -p sistema_auth -e "SHOW TABLES;"
```

### Opción C: Script Automatizado (Si SOURCE funciona)

```bash
mysql -u root -p sistema_auth < database/migrations/RUN_ALL_MIGRATIONS.sql
```

---

## 🔧 PASO 3: Configurar Variables de Entorno

### 1. Actualizar `.env`

Edita el archivo `.env` y configura las credenciales de MySQL:

```env
# ============================================
# CONFIGURACIÓN DE BASE DE DATOS MYSQL
# ============================================

# Host de la base de datos
DB_HOST=localhost

# Puerto de MySQL (default: 3306)
DB_PORT=3306

# Nombre de la base de datos
DB_NAME=sistema_auth

# Usuario de MySQL
DB_USER=root

# Contraseña de MySQL (la que configuraste en MySQL)
DB_PASSWORD=tu_contraseña_aqui
```

**⚠️ IMPORTANTE:** Reemplaza `tu_contraseña_aqui` con tu contraseña real de MySQL.

### 2. Verificar que `.env` existe

Si no existe, copia desde `.env.example`:

```bash
copy .env.example .env
```

---

## 📝 PASO 4: Reemplazar Modelos

### 1. Hacer Backup del Modelo Antiguo

```bash
# Renombrar el modelo viejo (por si acaso)
move src\models\User.js src\models\User.memory.js
```

### 2. Usar el Nuevo Modelo MySQL

```bash
# Copiar el modelo MySQL
copy src\models\User.mysql.js src\models\User.js
```

### 3. Si vas a usar Tareas, haz lo mismo

```bash
# Copiar el modelo de tareas
copy src\models\Task.mysql.js src\models\Task.js
```

---

## 🧪 PASO 5: Probar la Conexión

### 1. Crear Script de Prueba

Crea: `scripts/test-db.js`

```javascript
const { testConnection } = require('../src/config/database');

async function test() {
  console.log('🧪 Probando conexión a MySQL...\n');

  const success = await testConnection();

  if (success) {
    console.log('\n✅ ¡Conexión exitosa!');
    console.log('   Tu aplicación está lista para usar MySQL\n');
    process.exit(0);
  } else {
    console.log('\n❌ Error de conexión');
    console.log('   Revisa las credenciales en .env\n');
    process.exit(1);
  }
}

test();
```

### 2. Ejecutar la Prueba

```bash
node scripts/test-db.js
```

**Si ves ✅ "Conexión exitosa"**, todo está bien!

**Si ves ❌ "Error de conexión":**
- Verifica que MySQL esté corriendo
- Revisa las credenciales en `.env`
- Verifica que la base de datos `sistema_auth` exista

---

## 🚀 PASO 6: Actualizar server.js

Edita `src/server.js` para verificar la conexión al inicio:

```javascript
const app = require('./app');
const config = require('./config/config');
const { testConnection } = require('./config/database');

const PORT = config.port;

// Función para iniciar el servidor
const startServer = async () => {
  try {
    // Probar conexión a MySQL
    await testConnection();

    // Iniciar servidor
    app.listen(PORT, () => {
      console.log(`Servidor corriendo en puerto ${PORT} en modo ${config.nodeEnv}`);
    });
  } catch (error) {
    console.error('Error al iniciar el servidor:', error.message);
    process.exit(1);
  }
};

startServer();
```

---

## 🎯 PASO 7: Insertar Datos de Prueba (Opcional)

### Ejecutar Seeds

```bash
mysql -u root -p sistema_auth < database/seeds/insert_sample_data.sql
```

Esto crea:
- 3 usuarios de prueba (password: `password123`)
- 5 tareas de ejemplo
- Logs de auditoría

**Emails de prueba:**
- `admin@example.com`
- `juan@example.com`
- `maria@example.com`

---

## 🧪 PASO 8: Probar el Sistema

### 1. Detener el Servidor Anterior

Si tienes el servidor corriendo, detenlo (`Ctrl + C`).

### 2. Iniciar el Servidor

```bash
npm run dev
```

Deberías ver:
```
✅ Conexión a MySQL establecida exitosamente
   Base de datos: sistema_auth
   Host: localhost:3306
Servidor corriendo en puerto 3000 en modo development
```

### 3. Probar Endpoints

**Registrar un usuario:**
```bash
curl -X POST http://localhost:3000/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{"name":"Test MySQL","email":"test@mysql.com","password":"password123"}'
```

**Login:**
```bash
curl -X POST http://localhost:3000/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email":"test@mysql.com","password":"password123"}'
```

### 4. Verificar en MySQL

```sql
USE sistema_auth;
SELECT * FROM users;
```

Deberías ver tu usuario recién creado!

---

## 📊 PASO 9: Ver los Datos en MySQL

### Consultas Útiles

```sql
-- Ver todos los usuarios
SELECT id, name, email, created_at FROM users;

-- Ver todas las tareas
SELECT
  t.id,
  u.name AS usuario,
  t.title,
  t.completed,
  t.created_at
FROM tasks t
JOIN users u ON t.user_id = u.id;

-- Contar usuarios
SELECT COUNT(*) as total_usuarios FROM users;

-- Contar tareas por usuario
SELECT
  u.name,
  COUNT(t.id) as total_tareas
FROM users u
LEFT JOIN tasks t ON u.id = t.user_id
GROUP BY u.id, u.name;
```

---

## 🔄 PASO 10: Migración de Datos Existentes (Si Aplica)

Si tienes datos en el sistema viejo que quieres migrar:

### Script de Migración

Crea: `scripts/migrate-data.js`

```javascript
const OldUser = require('../src/models/User.memory');
const NewUser = require('../src/models/User.mysql');

async function migrate() {
  console.log('🔄 Migrando datos...\n');

  try {
    // Obtener usuarios del modelo viejo
    const oldUsers = OldUser.users; // Acceder al array directamente

    console.log(`📦 Encontrados ${oldUsers.length} usuarios para migrar`);

    // Insertar cada usuario en MySQL
    for (const user of oldUsers) {
      try {
        await NewUser.create({
          email: user.email,
          password: user.password, // Ya está hasheado
          name: user.name
        });
        console.log(`✅ Migrado: ${user.email}`);
      } catch (error) {
        console.log(`⚠️  Error con ${user.email}: ${error.message}`);
      }
    }

    console.log('\n✅ Migración completada!');
    process.exit(0);
  } catch (error) {
    console.error('❌ Error en migración:', error.message);
    process.exit(1);
  }
}

migrate();
```

**Ejecutar:**
```bash
node scripts/migrate-data.js
```

---

## 🛡️ PASO 11: Actualizar Tests

Los tests necesitan usar la base de datos de prueba.

### 1. Crear Base de Datos de Test

```sql
CREATE DATABASE sistema_auth_test CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
```

### 2. Ejecutar Migraciones en Test

```bash
mysql -u root -p sistema_auth_test < database/migrations/001_create_users_table.sql
mysql -u root -p sistema_auth_test < database/migrations/002_create_tasks_table.sql
```

### 3. Configurar Variables de Test

Edita `package.json`:

```json
{
  "scripts": {
    "test": "NODE_ENV=test DB_NAME=sistema_auth_test jest --coverage"
  }
}
```

---

## ✅ Checklist de Migración

- [ ] MySQL instalado y corriendo
- [ ] Base de datos `sistema_auth` creada
- [ ] Migraciones ejecutadas (4 tablas creadas)
- [ ] Variables de entorno configuradas en `.env`
- [ ] Dependencia `mysql2` instalada (`npm install mysql2`)
- [ ] Modelos reemplazados (User.js, Task.js)
- [ ] server.js actualizado con testConnection
- [ ] Conexión probada con `scripts/test-db.js`
- [ ] Servidor iniciado exitosamente
- [ ] Endpoints probados (register, login)
- [ ] Datos verificados en MySQL

---

## 🎉 ¡Migración Completada!

Tu sistema ahora usa MySQL. Los datos son **persistentes** y no se pierden al reiniciar.

---

## 🔍 Troubleshooting

### Error: "Access denied for user"

**Solución:**
```bash
# Resetear contraseña de MySQL
mysql -u root -p
ALTER USER 'root'@'localhost' IDENTIFIED BY 'nueva_contraseña';
FLUSH PRIVILEGES;
```

### Error: "Database doesn't exist"

**Solución:**
```sql
CREATE DATABASE sistema_auth CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
```

### Error: "Can't connect to MySQL server"

**Solución:**
```bash
# Verificar que MySQL esté corriendo
# Windows:
net start MySQL80

# Mac:
brew services start mysql

# Linux:
sudo systemctl start mysql
```

### Error: "Table doesn't exist"

**Solución:**
Ejecuta las migraciones nuevamente:
```bash
mysql -u root -p sistema_auth < database/migrations/001_create_users_table.sql
```

---

## 📚 Próximos Pasos

1. **Backup Automático:**
   - Configura backups diarios de la base de datos
   - Script: `scripts/backup-db.sh`

2. **Optimización:**
   - Configura índices adicionales según uso
   - Monitorea queries lentas

3. **Seguridad:**
   - Crea usuario MySQL específico para la app (no uses root)
   - Usa contraseñas fuertes

4. **Producción:**
   - Configura MySQL en servidor de producción
   - Usa variables de entorno seguras
   - Habilita SSL para conexión

---

## 📖 Documentación Creada

- `database/DIAGRAMA_RELACIONES.md` - Esquema de tablas y relaciones
- `database/migrations/` - Scripts de creación de tablas
- `database/seeds/` - Datos de prueba
- `src/models/User.mysql.js` - Modelo de usuario con MySQL
- `src/models/Task.mysql.js` - Modelo de tareas con MySQL
- `src/config/database.js` - Configuración de conexión

---

**¿Listo para producción?** Tu sistema ahora es **robusto, escalable y persistente**. 🚀
