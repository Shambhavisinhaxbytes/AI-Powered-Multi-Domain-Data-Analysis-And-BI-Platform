const express = require('express');
const pool = require('../config/db');
const router = express.Router();

const rupees = value => '₹' + Number(value).toLocaleString('en-IN');
const completed = "FROM sales WHERE order_status = 'Completed'";

async function getAnswer(q) {
  if (q.includes('month')) {
    const [rows] = await pool.query(`
      SELECT DATE_FORMAT(sale_date, '%Y-%m') AS month, SUM(net_amount) AS revenue
      ${completed} GROUP BY month ORDER BY month DESC LIMIT 6`);
    return 'Monthly sales: ' + rows.map(r => `${r.month}: ${rupees(r.revenue)}`).join('; ');
  }
  if (q.includes('revenue')) {
    const [[row]] = await pool.query(`SELECT SUM(net_amount) AS total ${completed}`);
    return `Total revenue is ${rupees(row.total)}.`;
  }
  if (q.includes('order')) {
    const [[row]] = await pool.query(`SELECT COUNT(*) AS total ${completed}`);
    return `There are ${row.total} completed orders.`;
  }
  if (q.includes('customer')) {
    const [[row]] = await pool.query('SELECT COUNT(*) AS total FROM customers');
    return `We have ${row.total} customers.`;
  }
  if (q.includes('product')) {
    const [[row]] = await pool.query(`
      SELECT p.product_name, SUM(s.quantity) AS sold
      FROM sales s JOIN products p ON s.product_id = p.product_id
      WHERE s.order_status = 'Completed'
      GROUP BY p.product_id, p.product_name ORDER BY sold DESC LIMIT 1`);
    return `The best-selling product is ${row.product_name} (${row.sold} units).`;
  }
  return 'You can ask about revenue, orders, customers, best-selling product or monthly sales.';
}

router.post('/', async (req, res) => {
  const question = req.body?.question;
  if (typeof question !== 'string' || !question.trim()) {
    return res.status(400).json({ status: 'error', message: 'Please send a question' });
  }
  try {
    res.json({ status: 'success', answer: await getAnswer(question.toLowerCase()) });
  } catch (error) {
    console.error(error);
    res.status(500).json({ status: 'error', message: 'Could not answer right now' });
  }
});

module.exports = router;