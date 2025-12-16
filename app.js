// app.js - Sistema Fichas (integración con sistema de autenticación)
require('dotenv').config();
const express = require('express');
const app = express();

// Middlewares globales
app.use(express.json());

// Importar rutas de autenticación desde sistemaAutenticacion
const authRoutes = require('../sistemaAutenticacion/src/routes/authRoutes');
app.use('/api/auth', authRoutes);

// Ruta de prueba
app.get('/', (req, res) => {
  res.json({ success: true, message: 'API de sistemaFichas funcionando correctamente' });
});

// Puerto desde .env o por defecto
const PORT = process.env.PORT || 3001;
app.listen(PORT, () => {
  console.log(`Servidor sistemaFichas escuchando en puerto ${PORT}`);
});
