const path = require('path');
const express = require('express');
const cors = require('cors');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
require('dotenv').config();

const pool = require('./db');

const app = express();
app.use(cors());
app.use(express.json({ limit: '5mb' }));

const JWT_SECRET = process.env.JWT_SECRET || 'dev-secret';
const JWT_EXPIRES = process.env.JWT_EXPIRES || '12h';

// ---- Auth middleware ----
function auth(requiredRole) {
  return (req, res, next) => {
    const header = req.headers.authorization || '';
    const token = header.startsWith('Bearer ') ? header.slice(7) : null;
    if (!token) return res.status(401).json({ error: 'missing token' });
    try {
      const payload = jwt.verify(token, JWT_SECRET);
      req.user = payload;
      if (requiredRole && payload.role !== requiredRole) {
        return res.status(403).json({ error: 'forbidden' });
      }
      next();
    } catch (_) {
      return res.status(401).json({ error: 'invalid token' });
    }
  };
}

// ---- Health ----
app.get('/api/health', (_req, res) => res.json({ ok: true }));

// ---- Login: returns a JWT ----
app.post('/api/login', async (req, res) => {
  try {
    const { username, password } = req.body || {};
    if (!username || !password) {
      return res.status(400).json({ error: 'username and password required' });
    }
    const [rows] = await pool.query(
      'SELECT id, username, password_hash, full_name, role, is_active FROM users WHERE username = ? LIMIT 1',
      [String(username).trim().toLowerCase()],
    );
    const user = rows[0];
    if (!user || !user.is_active) {
      return res.status(401).json({ error: 'invalid credentials' });
    }
    const ok = await bcrypt.compare(password, user.password_hash);
    if (!ok) return res.status(401).json({ error: 'invalid credentials' });

    const token = jwt.sign(
      { sub: user.id, username: user.username, role: user.role },
      JWT_SECRET,
      { expiresIn: JWT_EXPIRES },
    );
    res.json({
      token,
      user: { username: user.username, fullName: user.full_name, role: user.role },
    });
  } catch (e) {
    res.status(500).json({ error: 'server error' });
  }
});

// ---- Product lookup by barcode (any logged-in user) ----
app.get('/api/product', auth(), async (req, res) => {
  try {
    const barcode = String(req.query.barcode || '').trim();
    if (!barcode) return res.status(400).json({ error: 'barcode required' });
    const [rows] = await pool.query(
      'SELECT barcode, name, sale_price, current_qty FROM products WHERE barcode = ? AND is_active = 1 LIMIT 1',
      [barcode],
    );
    if (!rows.length) return res.status(404).json({ error: 'not found' });
    const p = rows[0];
    res.json({
      name: p.name,
      sale_price: Number(p.sale_price),
      current_qty: Number(p.current_qty),
    });
  } catch (e) {
    res.status(500).json({ error: 'server error' });
  }
});

// ---- List all products (for the manager dashboard) ----
app.get('/api/products', auth(), async (req, res) => {
  try {
    const q = String(req.query.q || '').trim();
    let sql =
      'SELECT id, barcode, name, sale_price, current_qty FROM products WHERE is_active = 1';
    const args = [];
    if (q) {
      sql += ' AND (name LIKE ? OR barcode LIKE ?)';
      args.push(`%${q}%`, `%${q}%`);
    }
    sql += ' ORDER BY name ASC LIMIT 1000';
    const [rows] = await pool.query(sql, args);
    res.json({
      count: rows.length,
      products: rows.map((p) => ({
        id: p.id,
        barcode: p.barcode,
        name: p.name,
        sale_price: Number(p.sale_price),
        current_qty: Number(p.current_qty),
      })),
    });
  } catch (e) {
    res.status(500).json({ error: 'server error' });
  }
});

// ---- Product sync from the POS (owner only) ----
// Body: { products: [ {id, barcode, name, sale_price, current_qty, is_active} ] }
app.post('/api/products/sync', auth('owner'), async (req, res) => {
  const items = Array.isArray(req.body?.products) ? req.body.products : null;
  if (!items) return res.status(400).json({ error: 'products array required' });
  const conn = await pool.getConnection();
  try {
    await conn.beginTransaction();
    for (const it of items) {
      await conn.query(
        `INSERT INTO products (id, barcode, name, sale_price, current_qty, is_active)
         VALUES (?, ?, ?, ?, ?, ?)
         ON DUPLICATE KEY UPDATE
           barcode=VALUES(barcode), name=VALUES(name),
           sale_price=VALUES(sale_price), current_qty=VALUES(current_qty),
           is_active=VALUES(is_active)`,
        [
          it.id,
          (it.barcode ?? null) || null,
          it.name ?? '',
          Number(it.sale_price ?? 0),
          Number(it.current_qty ?? 0),
          it.is_active === false ? 0 : 1,
        ],
      );
    }
    await conn.commit();
    res.json({ ok: true, count: items.length });
  } catch (e) {
    await conn.rollback();
    res.status(500).json({ error: 'sync failed' });
  } finally {
    conn.release();
  }
});

// ---- Serve the built employee web app (if present) ----
const webDir = path.join(__dirname, '..', 'public');
app.use(express.static(webDir));
app.get('*', (req, res, next) => {
  if (req.path.startsWith('/api/')) return next();
  res.sendFile(path.join(webDir, 'index.html'), (err) => {
    if (err) res.status(404).send('Web app not built yet.');
  });
});

const PORT = Number(process.env.PORT || 3000);
app.listen(PORT, '0.0.0.0', () => {
  console.log(`Market POS server on http://localhost:${PORT}`);
});
