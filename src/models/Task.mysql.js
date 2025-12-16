const { query } = require('../config/database');

class Task {
  // Crear una nueva tarea
  static async create({ userId, title, description, priority = 'medium', dueDate = null }) {
    const sql = `
      INSERT INTO tasks (id, user_id, title, description, priority, due_date)
      VALUES (UUID(), ?, ?, ?, ?, ?)
    `;

    const result = await query(sql, [userId, title, description, priority, dueDate]);

    // Obtener la tarea creada
    const insertId = result.insertId;

    // Como usamos UUID, necesitamos buscar por los datos insertados
    const tasks = await query(
      'SELECT * FROM tasks WHERE user_id = ? AND title = ? ORDER BY created_at DESC LIMIT 1',
      [userId, title]
    );

    return tasks[0];
  }

  // Buscar tarea por ID
  static async findById(id) {
    const sql = 'SELECT * FROM tasks WHERE id = ? LIMIT 1';
    const results = await query(sql, [id]);

    return results.length > 0 ? results[0] : null;
  }

  // Buscar todas las tareas de un usuario
  static async findByUserId(userId) {
    const sql = `
      SELECT * FROM tasks
      WHERE user_id = ?
      ORDER BY
        CASE WHEN completed = 0 THEN 0 ELSE 1 END,
        due_date ASC,
        created_at DESC
    `;

    const results = await query(sql, [userId]);
    return results;
  }

  // Buscar tareas pendientes de un usuario
  static async findPendingByUserId(userId) {
    const sql = `
      SELECT * FROM tasks
      WHERE user_id = ? AND completed = FALSE
      ORDER BY due_date ASC, priority DESC, created_at DESC
    `;

    const results = await query(sql, [userId]);
    return results;
  }

  // Buscar tareas completadas de un usuario
  static async findCompletedByUserId(userId) {
    const sql = `
      SELECT * FROM tasks
      WHERE user_id = ? AND completed = TRUE
      ORDER BY updated_at DESC
    `;

    const results = await query(sql, [userId]);
    return results;
  }

  // Actualizar tarea
  static async update(id, updates) {
    const allowedFields = ['title', 'description', 'completed', 'priority', 'due_date'];
    const fieldsToUpdate = [];
    const values = [];

    // Construir query dinámicamente
    for (const [key, value] of Object.entries(updates)) {
      // Convertir camelCase a snake_case
      const snakeKey = key.replace(/[A-Z]/g, letter => `_${letter.toLowerCase()}`);

      if (allowedFields.includes(snakeKey)) {
        fieldsToUpdate.push(`${snakeKey} = ?`);
        values.push(value);
      }
    }

    if (fieldsToUpdate.length === 0) {
      throw new Error('No hay campos válidos para actualizar');
    }

    // Agregar ID al final
    values.push(id);

    const sql = `
      UPDATE tasks
      SET ${fieldsToUpdate.join(', ')}
      WHERE id = ?
    `;

    await query(sql, values);

    // Retornar tarea actualizada
    return await this.findById(id);
  }

  // Marcar tarea como completada
  static async markAsCompleted(id) {
    const sql = 'UPDATE tasks SET completed = TRUE WHERE id = ?';
    await query(sql, [id]);

    return await this.findById(id);
  }

  // Marcar tarea como pendiente
  static async markAsPending(id) {
    const sql = 'UPDATE tasks SET completed = FALSE WHERE id = ?';
    await query(sql, [id]);

    return await this.findById(id);
  }

  // Eliminar tarea
  static async delete(id) {
    const sql = 'DELETE FROM tasks WHERE id = ?';
    const result = await query(sql, [id]);

    return result.affectedRows > 0;
  }

  // Eliminar todas las tareas de un usuario
  static async deleteByUserId(userId) {
    const sql = 'DELETE FROM tasks WHERE user_id = ?';
    const result = await query(sql, [userId]);

    return result.affectedRows;
  }

  // Contar tareas de un usuario
  static async countByUserId(userId) {
    const sql = `
      SELECT
        COUNT(*) as total,
        SUM(CASE WHEN completed = TRUE THEN 1 ELSE 0 END) as completed,
        SUM(CASE WHEN completed = FALSE THEN 1 ELSE 0 END) as pending
      FROM tasks
      WHERE user_id = ?
    `;

    const results = await query(sql, [userId]);
    return results[0];
  }

  // Buscar tareas que vencen pronto
  static async findDueSoon(userId, days = 7) {
    const sql = `
      SELECT * FROM tasks
      WHERE user_id = ?
        AND completed = FALSE
        AND due_date IS NOT NULL
        AND due_date BETWEEN CURDATE() AND DATE_ADD(CURDATE(), INTERVAL ? DAY)
      ORDER BY due_date ASC
    `;

    const results = await query(sql, [userId, days]);
    return results;
  }

  // Buscar tareas vencidas
  static async findOverdue(userId) {
    const sql = `
      SELECT * FROM tasks
      WHERE user_id = ?
        AND completed = FALSE
        AND due_date IS NOT NULL
        AND due_date < CURDATE()
      ORDER BY due_date ASC
    `;

    const results = await query(sql, [userId]);
    return results;
  }

  // Eliminar todas las tareas (solo para tests)
  static async deleteAll() {
    if (process.env.NODE_ENV !== 'test') {
      throw new Error('deleteAll solo puede ejecutarse en entorno de test');
    }

    const sql = 'DELETE FROM tasks';
    await query(sql);

    return true;
  }

  // Estadísticas globales
  static async getStatistics() {
    const sql = `
      SELECT
        COUNT(*) as total_tasks,
        SUM(CASE WHEN completed = TRUE THEN 1 ELSE 0 END) as completed_tasks,
        SUM(CASE WHEN completed = FALSE THEN 1 ELSE 0 END) as pending_tasks,
        COUNT(DISTINCT user_id) as users_with_tasks
      FROM tasks
    `;

    const results = await query(sql);
    return results[0];
  }
}

module.exports = Task;
