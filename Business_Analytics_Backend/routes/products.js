const express = require('express');
const pool = require('../config/db');
const router = express.Router();

function send(sql) {
  return async (req, res) => {
    try {
      const [rows] = await pool.query(sql);
      res.json(rows.map(row => {
        if ('revenue' in row) row.revenue = Number(row.revenue);
        if ('quantitySold' in row) row.quantitySold = Number(row.quantitySold);
        return row;
      }));
    } catch (error) {
      console.error(error);
      res.status(500).json({ status: 'error', message: 'Could not load product data' });
    }
  };
}

router.get('/', send(`
  SELECT product_id, product_name, category, unit_price, stock_quantity
  FROM products ORDER BY product_id
`));

router.get('/best-selling', send(`
  SELECT p.product_id, p.product_name,
         SUM(s.quantity) AS quantitySold, SUM(s.net_amount) AS revenue
  FROM sales s JOIN products p ON s.product_id = p.product_id
  WHERE s.order_status = 'Completed'
  GROUP BY p.product_id, p.product_name
  ORDER BY quantitySold DESC LIMIT 10
`));

router.get('/categories', send(`
  SELECT p.category,
         SUM(s.quantity) AS quantitySold, SUM(s.net_amount) AS revenue
  FROM sales s JOIN products p ON s.product_id = p.product_id
  WHERE s.order_status = 'Completed'
  GROUP BY p.category ORDER BY revenue DESC
`));

module.exports = router;