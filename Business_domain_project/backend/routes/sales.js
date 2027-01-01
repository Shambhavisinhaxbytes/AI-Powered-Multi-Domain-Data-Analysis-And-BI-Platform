const express = require('express');
const pool = require('../config/db');
const router = express.Router();

function send(sql, params = []) {
  return async (req, res) => {
    try {
      const values = typeof params === 'function' ? params(req) : params;
      const [rows] = await pool.query(sql, values);
      res.json(rows.map(row => ('revenue' in row ? { ...row, revenue: Number(row.revenue) } : row)));
    } catch (error) {
      console.error(error);
      res.status(500).json({ status: 'error', message: 'Could not load sales data' });
    }
  };
}

// Latest sales
router.get('/', send(`
  SELECT sale_id, customer_id, product_id,
         DATE_FORMAT(sale_date, '%Y-%m-%d') AS sale_date,
         quantity, total_amount, sales_channel, order_status
  FROM sales ORDER BY sales.sale_date DESC, sale_id DESC LIMIT ?
`, req => [Math.min(Math.max(parseInt(req.query.limit) || 100, 1), 500)]));

router.get('/monthly', send(`
  SELECT DATE_FORMAT(sale_date, '%Y-%m') AS month, SUM(net_amount) AS revenue
  FROM sales WHERE order_status = 'Completed'
  GROUP BY month ORDER BY month
`));

// Last 30 days that had sales
router.get('/daily', send(`
  SELECT DATE_FORMAT(sale_date, '%Y-%m-%d') AS day, SUM(net_amount) AS revenue
  FROM sales WHERE order_status = 'Completed'
  GROUP BY day ORDER BY day DESC LIMIT 30
`));

router.get('/region', send(`
  SELECT c.state AS region, SUM(s.net_amount) AS revenue
  FROM sales s JOIN customers c ON s.customer_id = c.customer_id
  WHERE s.order_status = 'Completed'
  GROUP BY c.state ORDER BY revenue DESC
`));

module.exports = router;