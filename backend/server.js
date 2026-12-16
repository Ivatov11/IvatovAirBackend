const express = require('express');
const cors = require('cors');
const helmet = require('helmet');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const { Pool } = require('pg');

const app = express();
app.use(helmet());
app.use(cors());
app.use(express.json({ limit: '20kb' }));

const pool = new Pool({
  connectionString: process.env.DATABASE_URL,
  ssl: process.env.DATABASE_URL?.includes('localhost')
    ? false
    : { rejectUnauthorized: false },
});

const PORT = process.env.PORT || 10000;
const JWT_SECRET = process.env.JWT_SECRET;
if (!process.env.DATABASE_URL || !JWT_SECRET) {
  console.error('DATABASE_URL va JWT_SECRET environment variables kerak.');
  process.exit(1);
}

const normalizePhone = (value) => String(value || '').replace(/[^\d+]/g, '');
const normalizeEmail = (value) => String(value || '').trim().toLowerCase();

function makeToken(user) {
  return jwt.sign({ sub: String(user.id) }, JWT_SECRET, { expiresIn: '30d' });
}

function publicUser(user) {
  return { id: user.id, phone: user.phone, email: user.email };
}

async function requireAuth(req, res, next) {
  try {
    const header = req.headers.authorization || '';
    const token = header.startsWith('Bearer ') ? header.slice(7) : '';
    if (!token) return res.status(401).json({ error: 'Avval tizimga kiring.' });
    const payload = jwt.verify(token, JWT_SECRET);
    const result = await pool.query(
      'SELECT id, phone, email FROM users WHERE id = $1',
      [payload.sub]
    );
    if (!result.rowCount) return res.status(401).json({ error: 'Hisob topilmadi.' });
    req.user = result.rows[0];
    next();
  } catch (_) {
    return res.status(401).json({ error: 'Sessiya yaroqsiz. Qayta kiring.' });
  }
}

app.get('/health', (_req, res) => res.json({ status: 'ok', service: 'ivatovair-api' }));

app.post('/auth/register', async (req, res) => {
  try {
    const phone = normalizePhone(req.body.phone);
    const email = normalizeEmail(req.body.email);
    const password = String(req.body.password || '');

    if (!/^\+?\d{9,15}$/.test(phone))
      return res.status(400).json({ error: 'Telefon raqam noto‘g‘ri.' });
    if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email))
      return res.status(400).json({ error: 'Email manzil noto‘g‘ri.' });
    if (password.length < 8 || password.length > 128)
      return res.status(400).json({ error: 'Parol 8–128 belgidan iborat bo‘lishi kerak.' });

    const passwordHash = await bcrypt.hash(password, 12);
    const result = await pool.query(
      `INSERT INTO users (phone, email, password_hash)
       VALUES ($1, $2, $3)
       RETURNING id, phone, email`,
      [phone, email, passwordHash]
    );
    const user = result.rows[0];
    return res.status(201).json({ token: makeToken(user), user: publicUser(user) });
  } catch (error) {
    if (error.code === '23505')
      return res.status(409).json({ error: 'Bu telefon raqam yoki email avval ro‘yxatdan o‘tgan.' });
    console.error(error);
    return res.status(500).json({ error: 'Serverda xatolik yuz berdi.' });
  }
});

app.post('/auth/login', async (req, res) => {
  try {
    const identifier = String(req.body.identifier || '').trim();
    const password = String(req.body.password || '');
    if (!identifier || !password)
      return res.status(400).json({ error: 'Email/telefon va parolni kiriting.' });

    const isEmail = identifier.includes('@');
    const value = isEmail ? normalizeEmail(identifier) : normalizePhone(identifier);
    const result = await pool.query(
      `SELECT id, phone, email, password_hash
       FROM users WHERE ${isEmail ? 'email' : 'phone'} = $1 LIMIT 1`,
      [value]
    );
    if (!result.rowCount || !(await bcrypt.compare(password, result.rows[0].password_hash)))
      return res.status(401).json({ error: 'Email/telefon yoki parol noto‘g‘ri.' });

    const user = result.rows[0];
    return res.json({ token: makeToken(user), user: publicUser(user) });
  } catch (error) {
    console.error(error);
    return res.status(500).json({ error: 'Serverda xatolik yuz berdi.' });
  }
});

app.get('/auth/me', requireAuth, (req, res) => res.json({ user: publicUser(req.user) }));

async function start() {
  await pool.query(`
    CREATE TABLE IF NOT EXISTS users (
      id BIGSERIAL PRIMARY KEY,
      phone VARCHAR(20) NOT NULL UNIQUE,
      email VARCHAR(254) NOT NULL UNIQUE,
      password_hash TEXT NOT NULL,
      created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
    )
  `);
  app.listen(PORT, '0.0.0.0', () => console.log(`IvatovAir API listening on ${PORT}`));
}
start().catch((error) => {
  console.error('Database initialization failed:', error);
  process.exit(1);
});
