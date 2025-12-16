const app = require('./app');
const config = require('./config/config');
const { testConnection } = require('./config/database');

const PORT = config.port;

// Función para iniciar el servidor
const startServer = async () => {
  try {
    // Verificar conexión a MySQL antes de iniciar
    console.log('🔍 Verificando conexión a la base de datos...');
    await testConnection();

    const server = app.listen(PORT, () => {
      console.log(`🚀 Servidor corriendo en puerto ${PORT}`);
      console.log(`   Entorno: ${config.nodeEnv}`);
      console.log(`   URL: http://localhost:${PORT}`);
    });

    // Manejo de errores del servidor
    server.on('error', (error) => {
      if (error.code === 'EADDRINUSE') {
        console.error(`❌ El puerto ${PORT} ya está en uso`);
      } else {
        console.error('❌ Error en el servidor:', error);
      }
      process.exit(1);
    });

    // Manejo de errores no capturados
    process.on('unhandledRejection', (err) => {
      console.error('❌ Error no manejado:', err);
      server.close(() => process.exit(1));
    });

    return server;
  } catch (error) {
    console.error('❌ Error al iniciar el servidor:', error.message);
    console.error('   Verifica la configuración de la base de datos en .env');
    process.exit(1);
  }
};

// Iniciar servidor solo si no estamos en modo test
if (process.env.NODE_ENV !== 'test') {
  startServer();
}

module.exports = app;
