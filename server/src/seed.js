// Seeds demo users and sample products. Run: npm run seed
const bcrypt = require('bcryptjs');
const pool = require('./db');

const users = [
  { username: 'owner', password: 'owner123', full_name: 'Owner', role: 'owner' },
  { username: 'ali', password: '1234', full_name: 'Ali', role: 'employee' },
];

const products = [
  { id: 1, barcode: '6291041500213', name: 'بيبسي 330مل', sale_price: 750, current_qty: 120 },
  { id: 2, barcode: '5449000000996', name: 'كوكا كولا 1لتر', sale_price: 1000, current_qty: 85 },
  { id: 3, barcode: '6281006000000', name: 'شيبس عائلي', sale_price: 1500, current_qty: 40 },
  { id: 4, barcode: '1234567890123', name: 'pop cake', sale_price: 500, current_qty: 403 },
  { id: 5, barcode: '9876543210987', name: 'snack', sale_price: 500, current_qty: 37 },
];

async function main() {
  for (const u of users) {
    const hash = await bcrypt.hash(u.password, 10);
    await pool.query(
      `INSERT INTO users (username, password_hash, full_name, role)
       VALUES (?, ?, ?, ?)
       ON DUPLICATE KEY UPDATE password_hash=VALUES(password_hash),
         full_name=VALUES(full_name), role=VALUES(role), is_active=1`,
      [u.username, hash, u.full_name, u.role],
    );
    console.log(`user: ${u.username} / ${u.password} (${u.role})`);
  }

  for (const p of products) {
    await pool.query(
      `INSERT INTO products (id, barcode, name, sale_price, current_qty, is_active)
       VALUES (?, ?, ?, ?, ?, 1)
       ON DUPLICATE KEY UPDATE barcode=VALUES(barcode), name=VALUES(name),
         sale_price=VALUES(sale_price), current_qty=VALUES(current_qty)`,
      [p.id, p.barcode, p.name, p.sale_price, p.current_qty],
    );
  }
  console.log(`seeded ${products.length} products`);
  await pool.end();
}

main().catch((e) => {
  console.error(e);
  process.exit(1);
});
