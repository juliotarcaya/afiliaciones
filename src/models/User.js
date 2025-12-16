const bcrypt = require('bcryptjs');

class User {
  constructor() {
    this.users = [];
    this.currentId = 1;
  }

  async create({ email, password, name }) {
    const existingUser = this.users.find(u => u.email === email);
    if (existingUser) {
      throw new Error('El usuario ya existe');
    }

    const salt = await bcrypt.genSalt(10);
    const hashedPassword = await bcrypt.hash(password, salt);

    const user = {
      id: this.currentId++,
      email,
      password: hashedPassword,
      name,
      createdAt: new Date()
    };

    this.users.push(user);

    const { password: _, ...userWithoutPassword } = user;
    return userWithoutPassword;
  }

  async findByEmail(email) {
    return this.users.find(u => u.email === email);
  }

  async findById(id) {
    const user = this.users.find(u => u.id === id);
    if (!user) return null;

    const { password: _, ...userWithoutPassword } = user;
    return userWithoutPassword;
  }

  async comparePassword(candidatePassword, hashedPassword) {
    return await bcrypt.compare(candidatePassword, hashedPassword);
  }

  async deleteAll() {
    this.users = [];
    this.currentId = 1;
  }
}

module.exports = new User();
