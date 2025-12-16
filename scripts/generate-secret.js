const crypto = require('crypto');

console.log('\n=== Generador de JWT Secret ===\n');
console.log('Copia este secret en tu archivo .env:\n');
console.log('JWT_SECRET=' + crypto.randomBytes(64).toString('hex'));
console.log('\n');
console.log('IMPORTANTE: Nunca compartas este secret ni lo subas a repositorios públicos.\n');
