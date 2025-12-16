const User = require('../src/models/User');

describe('User Model Tests', () => {
  beforeEach(async () => {
    await User.deleteAll();
  });

  afterEach(async () => {
    await User.deleteAll();
  });

  describe('create', () => {
    it('debe crear un usuario correctamente', async () => {
      const userData = {
        name: 'Test User',
        email: 'test@example.com',
        password: 'password123'
      };

      const user = await User.create(userData);

      expect(user).toHaveProperty('id');
      expect(user.email).toBe(userData.email);
      expect(user.name).toBe(userData.name);
      expect(user).not.toHaveProperty('password');
      expect(user).toHaveProperty('createdAt');
    });

    it('debe hashear la contraseña', async () => {
      const userData = {
        name: 'Test User',
        email: 'test@example.com',
        password: 'password123'
      };

      await User.create(userData);
      const storedUser = await User.findByEmail(userData.email);

      expect(storedUser.password).not.toBe(userData.password);
      expect(storedUser.password).toMatch(/^\$2[ayb]\$.{56}$/);
    });

    it('debe lanzar error si el usuario ya existe', async () => {
      const userData = {
        name: 'Test User',
        email: 'test@example.com',
        password: 'password123'
      };

      await User.create(userData);

      await expect(User.create(userData)).rejects.toThrow('El usuario ya existe');
    });
  });

  describe('findByEmail', () => {
    it('debe encontrar un usuario por email', async () => {
      const userData = {
        name: 'Test User',
        email: 'test@example.com',
        password: 'password123'
      };

      await User.create(userData);
      const user = await User.findByEmail(userData.email);

      expect(user).toBeDefined();
      expect(user.email).toBe(userData.email);
    });

    it('debe retornar undefined si el usuario no existe', async () => {
      const user = await User.findByEmail('noexiste@example.com');
      expect(user).toBeUndefined();
    });
  });

  describe('findById', () => {
    it('debe encontrar un usuario por id', async () => {
      const userData = {
        name: 'Test User',
        email: 'test@example.com',
        password: 'password123'
      };

      const createdUser = await User.create(userData);
      const user = await User.findById(createdUser.id);

      expect(user).toBeDefined();
      expect(user.id).toBe(createdUser.id);
      expect(user.email).toBe(userData.email);
      expect(user).not.toHaveProperty('password');
    });

    it('debe retornar null si el usuario no existe', async () => {
      const user = await User.findById(999);
      expect(user).toBeNull();
    });
  });

  describe('comparePassword', () => {
    it('debe retornar true con contraseña correcta', async () => {
      const userData = {
        name: 'Test User',
        email: 'test@example.com',
        password: 'password123'
      };

      await User.create(userData);
      const storedUser = await User.findByEmail(userData.email);
      const isValid = await User.comparePassword('password123', storedUser.password);

      expect(isValid).toBe(true);
    });

    it('debe retornar false con contraseña incorrecta', async () => {
      const userData = {
        name: 'Test User',
        email: 'test@example.com',
        password: 'password123'
      };

      await User.create(userData);
      const storedUser = await User.findByEmail(userData.email);
      const isValid = await User.comparePassword('wrongpassword', storedUser.password);

      expect(isValid).toBe(false);
    });
  });
});
