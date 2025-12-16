const bcrypt = require('bcryptjs');
const { query } = require('../config/database');

class User {
  // Crear un nuevo usuario
  static async create({ email, password, name }) {
    // Verificar si el usuario ya existe
    const existingUser = await this.findByEmail(email);

    if (existingUser) {
      const error = new Error('El usuario ya existe');
      error.statusCode = 400;
      throw error;
    }

    // Hashear contraseña
    const salt = await bcrypt.genSalt(10);
    const hashedPassword = await bcrypt.hash(password, salt);

    // Insertar usuario en la base de datos
    const sql = `
      INSERT INTO users (id, name, email, password)
      VALUES (UUID(), ?, ?, ?)
    `;

    const result = await query(sql, [name, email, hashedPassword]);

    // Obtener el usuario creado
    const newUser = await this.findByEmail(email);

    // Retornar sin contraseña
    const { password: _, ...userWithoutPassword } = newUser;
    return userWithoutPassword;
  }

  // Buscar usuario por email
  static async findByEmail(email) {
    const sql = 'SELECT * FROM users WHERE email = ? LIMIT 1';
    const results = await query(sql, [email]);

    return results.length > 0 ? results[0] : null;
  }

  // Buscar usuario por ID
  static async findById(id) {
    const sql = 'SELECT * FROM users WHERE id = ? LIMIT 1';
    const results = await query(sql, [id]);

    if (results.length === 0) {
      return null;
    }

    // Retornar sin contraseña
    const { password, ...userWithoutPassword } = results[0];
    return userWithoutPassword;
  }

  // Obtener todos los usuarios
  static async findAll() {
    const sql = 'SELECT id, name, email, created_at, updated_at FROM users ORDER BY created_at DESC';
    const results = await query(sql);

    return results;
  }

  // Actualizar usuario
  static async update(id, updates) {
    const allowedFields = ['name', 'email'];
    const fieldsToUpdate = [];
    const values = [];

    // Construir query dinámicamente
    for (const [key, value] of Object.entries(updates)) {
      if (allowedFields.includes(key)) {
        fieldsToUpdate.push(`${key} = ?`);
        values.push(value);
      }
    }

    if (fieldsToUpdate.length === 0) {
      throw new Error('No hay campos válidos para actualizar');
    }

    // Agregar ID al final
    values.push(id);

    const sql = `
      UPDATE users
      SET ${fieldsToUpdate.join(', ')}
      WHERE id = ?
    `;

    await query(sql, values);

    // Retornar usuario actualizado
    return await this.findById(id);
  }

  // Actualizar contraseña
  static async updatePassword(id, newPassword) {
    const salt = await bcrypt.genSalt(10);
    const hashedPassword = await bcrypt.hash(newPassword, salt);

    const sql = 'UPDATE users SET password = ? WHERE id = ?';
    await query(sql, [hashedPassword, id]);

    return true;
  }

  // Eliminar usuario
  static async delete(id) {
    const sql = 'DELETE FROM users WHERE id = ?';
    const result = await query(sql, [id]);

    return result.affectedRows > 0;
  }

  // Comparar contraseña
  static async comparePassword(candidatePassword, hashedPassword) {
    return await bcrypt.compare(candidatePassword, hashedPassword);
  }

  // Eliminar todos los usuarios (solo para tests)
  static async deleteAll() {
    if (process.env.NODE_ENV !== 'test') {
      throw new Error('deleteAll solo puede ejecutarse en entorno de test');
    }

    const sql = 'DELETE FROM users';
    await query(sql);

    return true;
  }

  // Contar usuarios
  static async count() {
    const sql = 'SELECT COUNT(*) as total FROM users';
    const results = await query(sql);

    return results[0].total;
  }
}

module.exports = User;
