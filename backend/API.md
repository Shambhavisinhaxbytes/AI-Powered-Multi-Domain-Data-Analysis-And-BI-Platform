# Backend API

Base URL: http://localhost:5000
Authentication: none

## Setup
1. Run `npm install` inside the backend folder.
2. Copy `.env.example` to `.env` and add your MySQL password.
3. Run `node import-data.js` once (it rebuilds the six tables).
4. Run `node server.js`.

## Endpoints
Values shown are examples of the format.

| Method and URL | Purpose | Example response |
|---|---|---|
| GET /api/test | Server check | {"status":"success","message":"..."} |
| GET /api/db-test | MySQL check | {"status":"success","message":"..."} |
| GET /api/dashboard | Dashboard cards | {"totalRevenue":44763426.4,"totalOrders":9170,"totalCustomers":1000,"totalProductsSold":28087} |
| GET /api/sales?limit=100 | Latest sales (max 500) | [{"sale_id":"...","customer_id":"...","product_id":"...","sale_date":"2026-12-31","quantity":2,"total_amount":1180,"sales_channel":"...","order_status":"Completed"}] |
| GET /api/sales/monthly | Monthly revenue, oldest first | [{"month":"2026-12","revenue":1000}] |
| GET /api/sales/daily | Last 30 sales days, newest first | [{"day":"2026-12-31","revenue":1000}] |
| GET /api/sales/region | Revenue by state | [{"region":"...","revenue":1000}] |
| GET /api/products | All products | [{"product_id":"...","product_name":"...","category":"...","unit_price":500,"stock_quantity":20}] |
| GET /api/products/best-selling | Top 10 by units | [{"product_id":"...","product_name":"...","quantitySold":50,"revenue":1000}] |
| GET /api/products/categories | Sales by category | [{"category":"...","quantitySold":50,"revenue":1000}] |
| GET /api/customers | All customers | [{"customer_id":"...","customer_name":"...","city":"...","state":"...","customer_segment":"Regular"}] |
| GET /api/customers/cities | Customers per city | [{"city":"...","customers":10}] |
| POST /api/chat | Body: {"question":"What is the total revenue?"} | {"status":"success","answer":"..."} |
| GET /api/analytics | Analytics (mock for now) | {"source":"mock","insights":["..."]} |

## Errors
Failures return {"status":"error","message":"..."}.
400: chat question missing. 500: server or database problem. 503: analytics service unavailable.