const mysql = require('mysql2/promise');
const config = require('./config');

// Configuración del pool de conexiones
const pool = mysql.createPool({
  host: process.env.DB_HOST || 'localhost',
  user: process.env.DB_USER || 'root',
  password: process.env.DB_PASSWORD || '',
  database: process.env.DB_NAME || 'sistema_auth',
  port: process.env.DB_PORT || 3306,
  waitForConnections: true,
  connectionLimit: 10,
  queueLimit: 0,
  enableKeepAlive: true,
  keepAliveInitialDelay: 0
});

// Función para verificar la conexión
const testConnection = async () => {
  try {
    const connection = await pool.getConnection();
    console.log('✅ Conexión a MySQL establecida exitosamente');
    console.log(`   Base de datos: ${process.env.DB_NAME || 'sistema_auth'}`);
    console.log(`   Host: ${process.env.DB_HOST || 'localhost'}:${process.env.DB_PORT || 3306}`);
    connection.release();
    return true;
  } catch (error) {
    console.error('❌ Error al conectar a MySQL:');
    console.error(`   ${error.message}`);
    console.error('\n   Verifica que:');
    console.error('   1. MySQL esté corriendo');
    console.error('   2. Las credenciales en .env sean correctas');
    console.error('   3. La base de datos exista\n');

    if (config.nodeEnv === 'production') {
      throw error; // En producción, fallar rápido
    }
    return false;
  }
};

// Función helper para ejecutar queries
const query = async (sql, params = []) => {
  try {
    const [results] = await pool.execute(sql, params);
    return results;
  } catch (error) {
    console.error('Error en query:', error.message);
    console.error('SQL:', sql);
    console.error('Params:', params);
    throw error;
  }
};

// Función helper para transacciones
const transaction = async (callback) => {
  const connection = await pool.getConnection();

  try {
    await connection.beginTransaction();
    const result = await callback(connection);
    await connection.commit();
    return result;
  } catch (error) {
    await connection.rollback();
    throw error;
  } finally {
    connection.release();
  }
};

// Cerrar pool al terminar la aplicación
const closePool = async () => {
  try {
    await pool.end();
    console.log('🔌 Pool de conexiones MySQL cerrado');
  } catch (error) {
    console.error('Error al cerrar pool:', error.message);
  }
};

// Manejar cierre graceful
process.on('SIGINT', async () => {
  await closePool();
  process.exit(0);
});

process.on('SIGTERM', async () => {
  await closePool();
  process.exit(0);
});

module.exports = {
  pool,
  query,
  transaction,
  testConnection,
  closePool
};
