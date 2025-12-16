# 🚀 Ejemplo: Crear un Proyecto Completo con Este Sistema

## Escenario: API de Gestión de Tareas (TODO List)

Vamos a crear una API completa que:
- ✅ Permite registro y login de usuarios
- ✅ Cada usuario puede crear/ver/eliminar sus propias tareas
- ✅ Las tareas están protegidas (solo el dueño puede verlas)

---

## PASO 1: Crear el Modelo de Tarea

**Archivo:** `src/models/Task.js`

```javascript
const crypto = require('crypto');

class Task {
  constructor() {
    this.tasks = [];
  }

  // Crear nueva tarea
  create(taskData) {
    const task = {
      id: crypto.randomUUID(),
      userId: taskData.userId,  // ID del usuario dueño
      title: taskData.title,
      description: taskData.description,
      completed: false,
      createdAt: new Date().toISOString()
    };

    this.tasks.push(task);
    return task;
  }

  // Obtener todas las tareas de un usuario
  findByUserId(userId) {
    return this.tasks.filter(task => task.userId === userId);
  }

  // Obtener una tarea por ID
  findById(taskId) {
    return this.tasks.find(task => task.id === taskId);
  }

  // Actualizar tarea
  update(taskId, updateData) {
    const taskIndex = this.tasks.findIndex(task => task.id === taskId);

    if (taskIndex === -1) {
      return null;
    }

    this.tasks[taskIndex] = {
      ...this.tasks[taskIndex],
      ...updateData
    };

    return this.tasks[taskIndex];
  }

  // Eliminar tarea
  delete(taskId) {
    const taskIndex = this.tasks.findIndex(task => task.id === taskId);

    if (taskIndex === -1) {
      return false;
    }

    this.tasks.splice(taskIndex, 1);
    return true;
  }

  // Limpiar todas las tareas (para tests)
  deleteAll() {
    this.tasks = [];
  }
}

// Singleton - Una sola instancia para toda la app
module.exports = new Task();
```

---

## PASO 2: Crear el Controlador de Tareas

**Archivo:** `src/controllers/taskController.js`

```javascript
const Task = require('../models/Task');

// Crear una tarea
const createTask = async (req, res, next) => {
  try {
    const { title, description } = req.body;
    const userId = req.user.id;  // Del middleware protect

    const task = Task.create({
      userId,
      title,
      description
    });

    res.status(201).json({
      success: true,
      message: 'Tarea creada exitosamente',
      data: { task }
    });
  } catch (error) {
    next(error);
  }
};

// Obtener todas las tareas del usuario autenticado
const getTasks = async (req, res, next) => {
  try {
    const userId = req.user.id;
    const tasks = Task.findByUserId(userId);

    res.status(200).json({
      success: true,
      data: {
        tasks,
        count: tasks.length
      }
    });
  } catch (error) {
    next(error);
  }
};

// Obtener una tarea específica
const getTask = async (req, res, next) => {
  try {
    const { id } = req.params;
    const task = Task.findById(id);

    if (!task) {
      return res.status(404).json({
        success: false,
        message: 'Tarea no encontrada'
      });
    }

    // Verificar que la tarea pertenece al usuario
    if (task.userId !== req.user.id) {
      return res.status(403).json({
        success: false,
        message: 'No tienes permiso para ver esta tarea'
      });
    }

    res.status(200).json({
      success: true,
      data: { task }
    });
  } catch (error) {
    next(error);
  }
};

// Actualizar una tarea
const updateTask = async (req, res, next) => {
  try {
    const { id } = req.params;
    const { title, description, completed } = req.body;

    const task = Task.findById(id);

    if (!task) {
      return res.status(404).json({
        success: false,
        message: 'Tarea no encontrada'
      });
    }

    // Verificar que la tarea pertenece al usuario
    if (task.userId !== req.user.id) {
      return res.status(403).json({
        success: false,
        message: 'No tienes permiso para modificar esta tarea'
      });
    }

    const updatedTask = Task.update(id, {
      title,
      description,
      completed
    });

    res.status(200).json({
      success: true,
      message: 'Tarea actualizada exitosamente',
      data: { task: updatedTask }
    });
  } catch (error) {
    next(error);
  }
};

// Eliminar una tarea
const deleteTask = async (req, res, next) => {
  try {
    const { id } = req.params;

    const task = Task.findById(id);

    if (!task) {
      return res.status(404).json({
        success: false,
        message: 'Tarea no encontrada'
      });
    }

    // Verificar que la tarea pertenece al usuario
    if (task.userId !== req.user.id) {
      return res.status(403).json({
        success: false,
        message: 'No tienes permiso para eliminar esta tarea'
      });
    }

    Task.delete(id);

    res.status(200).json({
      success: true,
      message: 'Tarea eliminada exitosamente'
    });
  } catch (error) {
    next(error);
  }
};

module.exports = {
  createTask,
  getTasks,
  getTask,
  updateTask,
  deleteTask
};
```

---

## PASO 3: Crear las Validaciones

**Archivo:** `src/middleware/taskValidators.js`

```javascript
const { body } = require('express-validator');

const createTaskValidation = [
  body('title')
    .trim()
    .notEmpty()
    .withMessage('El título es requerido')
    .isLength({ min: 3, max: 100 })
    .withMessage('El título debe tener entre 3 y 100 caracteres'),
  body('description')
    .optional()
    .trim()
    .isLength({ max: 500 })
    .withMessage('La descripción no puede tener más de 500 caracteres')
];

const updateTaskValidation = [
  body('title')
    .optional()
    .trim()
    .isLength({ min: 3, max: 100 })
    .withMessage('El título debe tener entre 3 y 100 caracteres'),
  body('description')
    .optional()
    .trim()
    .isLength({ max: 500 })
    .withMessage('La descripción no puede tener más de 500 caracteres'),
  body('completed')
    .optional()
    .isBoolean()
    .withMessage('El campo completed debe ser true o false')
];

module.exports = {
  createTaskValidation,
  updateTaskValidation
};
```

---

## PASO 4: Crear las Rutas

**Archivo:** `src/routes/taskRoutes.js`

```javascript
const express = require('express');
const router = express.Router();
const {
  createTask,
  getTasks,
  getTask,
  updateTask,
  deleteTask
} = require('../controllers/taskController');
const { protect } = require('../middleware/auth');
const { validate } = require('../middleware/validators');
const {
  createTaskValidation,
  updateTaskValidation
} = require('../middleware/taskValidators');

// Todas las rutas de tareas están protegidas
// Solo usuarios autenticados pueden acceder

// Crear tarea
router.post('/', protect, createTaskValidation, validate, createTask);

// Obtener todas las tareas del usuario
router.get('/', protect, getTasks);

// Obtener una tarea específica
router.get('/:id', protect, getTask);

// Actualizar tarea
router.put('/:id', protect, updateTaskValidation, validate, updateTask);

// Eliminar tarea
router.delete('/:id', protect, deleteTask);

module.exports = router;
```

---

## PASO 5: Registrar las Rutas en la App

**Archivo:** `src/app.js` (modificar)

```javascript
const express = require('express');
const cors = require('cors');
const helmet = require('helmet');
const authRoutes = require('./routes/authRoutes');
const taskRoutes = require('./routes/taskRoutes');  // ← NUEVA LÍNEA
const { errorHandler, notFound } = require('./middleware/errorHandler');

const app = express();

// Security Headers - Helmet
app.use(helmet({
  contentSecurityPolicy: {
    directives: {
      defaultSrc: ["'self'"],
      scriptSrc: ["'self'"],
      styleSrc: ["'self'"],
      imgSrc: ["'self'"],
      connectSrc: ["'self'"],
      fontSrc: ["'self'"],
      objectSrc: ["'none'"],
      mediaSrc: ["'self'"],
      frameSrc: ["'none'"]
    }
  },
  hsts: {
    maxAge: 31536000,
    includeSubDomains: true,
    preload: true
  }
}));

// CORS Configuration
const corsOptions = {
  origin: process.env.ALLOWED_ORIGINS
    ? process.env.ALLOWED_ORIGINS.split(',')
    : 'http://localhost:3000',
  credentials: true,
  optionsSuccessStatus: 200,
  maxAge: 86400
};

app.use(cors(corsOptions));
app.use(express.json());
app.use(express.urlencoded({ extended: true }));

app.get('/', (req, res) => {
  res.json({
    success: true,
    message: 'API de autenticación y tareas funcionando correctamente',
    endpoints: {
      auth: '/api/auth',
      tasks: '/api/tasks'
    }
  });
});

app.use('/api/auth', authRoutes);
app.use('/api/tasks', taskRoutes);  // ← NUEVA LÍNEA

app.use(notFound);
app.use(errorHandler);

module.exports = app;
```

---

## PASO 6: Probar la API Completa

### 1. Registrar Usuario

```http
POST http://localhost:3000/api/auth/register
Content-Type: application/json

{
  "name": "María García",
  "email": "maria@example.com",
  "password": "password123"
}
```

**Respuesta:** Guarda el `token`

---

### 2. Crear Tareas

```http
POST http://localhost:3000/api/tasks
Content-Type: application/json
Authorization: Bearer TU_TOKEN_AQUI

{
  "title": "Comprar comida",
  "description": "Ir al supermercado"
}
```

```http
POST http://localhost:3000/api/tasks
Content-Type: application/json
Authorization: Bearer TU_TOKEN_AQUI

{
  "title": "Estudiar Node.js",
  "description": "Completar el tutorial de JWT"
}
```

---

### 3. Ver Todas las Tareas

```http
GET http://localhost:3000/api/tasks
Authorization: Bearer TU_TOKEN_AQUI
```

**Respuesta:**
```json
{
  "success": true,
  "data": {
    "tasks": [
      {
        "id": "xxx-xxx-xxx",
        "userId": "yyy-yyy-yyy",
        "title": "Comprar comida",
        "description": "Ir al supermercado",
        "completed": false,
        "createdAt": "2025-12-14T..."
      },
      {
        "id": "zzz-zzz-zzz",
        "userId": "yyy-yyy-yyy",
        "title": "Estudiar Node.js",
        "description": "Completar el tutorial de JWT",
        "completed": false,
        "createdAt": "2025-12-14T..."
      }
    ],
    "count": 2
  }
}
```

---

### 4. Actualizar Tarea (marcar como completada)

```http
PUT http://localhost:3000/api/tasks/xxx-xxx-xxx
Content-Type: application/json
Authorization: Bearer TU_TOKEN_AQUI

{
  "completed": true
}
```

---

### 5. Eliminar Tarea

```http
DELETE http://localhost:3000/api/tasks/xxx-xxx-xxx
Authorization: Bearer TU_TOKEN_AQUI
```

---

## 🔒 Seguridad Implementada

### 1. Autenticación Requerida
Todas las rutas de tareas requieren el middleware `protect`:
```javascript
router.get('/', protect, getTasks);
```

### 2. Autorización por Usuario
Cada usuario solo puede ver/editar/eliminar SUS propias tareas:
```javascript
if (task.userId !== req.user.id) {
  return res.status(403).json({
    success: false,
    message: 'No tienes permiso...'
  });
}
```

### 3. Validación de Datos
Todos los inputs son validados:
```javascript
body('title').trim().notEmpty().isLength({ min: 3, max: 100 })
```

---

## 📱 Ejemplo de Frontend (React)

```javascript
import { useState, useEffect } from 'react';

const API_URL = 'http://localhost:3000/api';

function App() {
  const [token, setToken] = useState(localStorage.getItem('token'));
  const [tasks, setTasks] = useState([]);

  // Login
  const login = async (email, password) => {
    const response = await fetch(`${API_URL}/auth/login`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ email, password })
    });

    const data = await response.json();

    if (data.success) {
      setToken(data.data.token);
      localStorage.setItem('token', data.data.token);
    }
  };

  // Obtener tareas
  const fetchTasks = async () => {
    const response = await fetch(`${API_URL}/tasks`, {
      headers: { 'Authorization': `Bearer ${token}` }
    });

    const data = await response.json();

    if (data.success) {
      setTasks(data.data.tasks);
    }
  };

  // Crear tarea
  const createTask = async (title, description) => {
    const response = await fetch(`${API_URL}/tasks`, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        'Authorization': `Bearer ${token}`
      },
      body: JSON.stringify({ title, description })
    });

    const data = await response.json();

    if (data.success) {
      fetchTasks(); // Recargar tareas
    }
  };

  // Marcar como completada
  const toggleTask = async (taskId, completed) => {
    await fetch(`${API_URL}/tasks/${taskId}`, {
      method: 'PUT',
      headers: {
        'Content-Type': 'application/json',
        'Authorization': `Bearer ${token}`
      },
      body: JSON.stringify({ completed: !completed })
    });

    fetchTasks();
  };

  // Eliminar tarea
  const deleteTask = async (taskId) => {
    await fetch(`${API_URL}/tasks/${taskId}`, {
      method: 'DELETE',
      headers: { 'Authorization': `Bearer ${token}` }
    });

    fetchTasks();
  };

  useEffect(() => {
    if (token) {
      fetchTasks();
    }
  }, [token]);

  return (
    <div>
      <h1>Mis Tareas</h1>
      {tasks.map(task => (
        <div key={task.id}>
          <input
            type="checkbox"
            checked={task.completed}
            onChange={() => toggleTask(task.id, task.completed)}
          />
          <span>{task.title}</span>
          <button onClick={() => deleteTask(task.id)}>Eliminar</button>
        </div>
      ))}
    </div>
  );
}

export default App;
```

---

## 🎯 Resumen

Has creado:
- ✅ Sistema de autenticación completo (registro + login)
- ✅ CRUD completo de tareas
- ✅ Autorización por usuario (cada uno ve solo sus tareas)
- ✅ Validación de datos
- ✅ Seguridad (tokens, headers, rate limiting)

**Todo esto sin base de datos** - Perfecto para aprender y desarrollar.

Cuando quieras migrar a producción, solo cambias el modelo para usar MongoDB/PostgreSQL/MySQL.

---

## 📚 Siguiente Paso

Aplica este mismo patrón para cualquier recurso:
- Productos
- Comentarios
- Posts de blog
- Pedidos
- etc.

**El flujo siempre es el mismo:**
1. Crear modelo
2. Crear controlador
3. Crear validaciones
4. Crear rutas con `protect`
5. Registrar en app.js

¡Ahora sí tienes un proyecto completo funcionando! 🚀
