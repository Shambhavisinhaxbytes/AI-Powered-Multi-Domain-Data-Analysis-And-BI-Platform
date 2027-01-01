require('dotenv').config();
const fs = require('fs');
const path = require('path');
const mysql = require('mysql2/promise');
const { parse } = require('csv-parse/sync');

const folder = path.join(__dirname, '..', 'Business_Dataset');
const tables = {
  customers: 'customer_id', vendors: 'vendor_id', products: 'product_id',
  sales: 'sale_id', transactions: 'transaction_id', expenses: 'expense_id'
};
const money = ['unit_price', 'unit_cost', 'net_amount', 'gst_amount', 'total_amount',
  'cost_amount', 'gross_profit', 'amount', 'discount_pct', 'gst_rate_pct'];

function typeOf(column) {
  if (column.endsWith('_id')) return 'VARCHAR(12)';
  if (column === 'transaction_date') return 'DATETIME';
  if (column.endsWith('_date')) return 'DATE';
  if (money.includes(column)) return 'DECIMAL(14,2)';
  if (['quantity', 'stock_quantity', 'reorder_level'].includes(column)) return 'INT';
  return 'VARCHAR(255)';
}

async function main() {
  const db = await mysql.createConnection({
    host: process.env.DB_HOST,
    port: process.env.DB_PORT,
    user: process.env.DB_USER,
    password: process.env.DB_PASSWORD
  });

  await db.query('CREATE DATABASE IF NOT EXISTS business_intelligence');
  await db.query('USE business_intelligence');

  for (const [table, key] of Object.entries(tables)) {
    const text = fs.readFileSync(path.join(folder, `${table}.csv`), 'utf8');
    const [columns, ...rows] = parse(text, { bom: true, skip_empty_lines: true });
    const definitions = columns.map(c => `\`${c}\` ${typeOf(c)}`).join(', ');

    await db.query(`DROP TABLE IF EXISTS ${table}`);
    await db.query(`CREATE TABLE ${table} (${definitions}, PRIMARY KEY (${key}))`);

    const values = rows.map(row => row.map(v => (v === '' ? null : v)));
    for (let i = 0; i < values.length; i += 1000) {
      await db.query('INSERT INTO ?? (??) VALUES ?', [table, columns, values.slice(i, i + 1000)]);
    }
    console.log(`${table}: ${values.length} rows imported`);
  }
  await db.end();
}

main().catch(error => {
  console.error(error.message);
  process.exit(1);
});