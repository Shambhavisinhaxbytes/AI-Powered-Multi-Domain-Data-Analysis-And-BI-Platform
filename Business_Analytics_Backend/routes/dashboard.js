const express = require('express');
const pool = require('../config/db');
const router = express.Router();

router.get('/', async (req, res) => {
  try {
    const [[sales]] = await pool.query(`
      SELECT SUM(net_amount) AS revenue,
             COUNT(*) AS orders,
             SUM(quantity) AS products
      FROM sales
      WHERE order_status = 'Completed'
    `);
    const [[customers]] = await pool.query('SELECT COUNT(*) AS total FROM customers');

    res.json({
      totalRevenue: Number(sales.revenue),
      totalOrders: sales.orders,
      totalCustomers: customers.total,
      totalProductsSold: Number(sales.products)
    });
  } catch (error) {
    console.error(error);
    res.status(500).json({ status: 'error', message: 'Could not load dashboard data' });
  }
});

module.exports = router;