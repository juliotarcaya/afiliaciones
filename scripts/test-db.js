const { testConnection, closePool } = require('../src/config/database');

async function test() {
  console.log('\n🧪 Probando conexión a MySQL...\n');
  console.log('='.repeat(50));

  try {
    const success = await testConnection();

    if (success) {
      console.log('='.repeat(50));
      console.log('\n✅ ¡Conexión exitosa!');
      console.log('   Tu aplicación está lista para usar MySQL');
      console.log('\n📋 Próximos pasos:');
      console.log('   1. Inicia el servidor: npm run dev');
      console.log('   2. Prueba los endpoints de autenticación');
      console.log('   3. Verifica los datos en MySQL Workbench\n');

      await closePool();
      process.exit(0);
    } else {
      console.log('='.repeat(50));
      console.log('\n❌ Error de conexión');
      console.log('\n🔍 Checklist:');
      console.log('   [ ] MySQL está corriendo');
      console.log('   [ ] Base de datos "sistema_auth" existe');
      console.log('   [ ] Credenciales en .env son correctas');
      console.log('   [ ] DB_PASSWORD está configurado\n');

      await closePool();
      process.exit(1);
    }
  } catch (error) {
    console.log('='.repeat(50));
    console.log('\n❌ Error inesperado:');
    console.error('   ', error.message);
    console.log('\n💡 Sugerencia:');
    console.log('   Revisa que todas las variables DB_* estén configuradas en .env\n');

    await closePool();
    process.exit(1);
  }
}

test();
