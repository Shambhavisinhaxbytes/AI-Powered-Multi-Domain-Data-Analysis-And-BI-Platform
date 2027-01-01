const express = require('express');
const pool = require('../config/db');
const router = express.Router();

function send(sql) {
  return async (req, res) => {
    try {
      const [rows] = await pool.query(sql);
      res.json(rows);
    } catch (error) {
      console.error(error);
      res.status(500).json({ status: 'error', message: 'Could not load customer data' });
    }
  };
}

router.get('/', send(`
  SELECT customer_id, customer_name, city, state, customer_segment
  FROM customers ORDER BY customer_id
`));

router.get('/cities', send(`
  SELECT city, COUNT(*) AS customers
  FROM customers GROUP BY city ORDER BY customers DESC
`));

module.exports = router;