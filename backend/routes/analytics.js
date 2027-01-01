const express = require('express');
const axios = require('axios');
const router = express.Router();

router.get('/', async (req, res) => {
  const baseUrl = process.env.PYTHON_API_URL;

  // Temporary reply until Khushi's service is ready
  if (!baseUrl) {
    return res.json({
      source: 'mock',
      insights: ['Sample insight: analytics service not connected yet']
    });
  }

  try {
    const response = await axios.get(`${baseUrl}/analytics`, { timeout: 5000 });
    res.json(response.data);
  } catch (error) {
    console.error(error.message);
    res.status(503).json({ status: 'error', message: 'Analytics service is unavailable' });
  }
});

module.exports = router;