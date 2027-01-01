
USE Business_Intelligence;
GO

-- 1. Overall Business KPIs
SELECT
    COUNT(*) AS Total_Completed_Orders,
    SUM(net_amount) AS Total_Revenue,
    SUM(gross_profit) AS Total_Gross_Profit,
    (SELECT SUM(amount)
     FROM dbo.expenses
     WHERE payment_status = 'Paid') AS Total_Paid_Expenses
FROM dbo.sales
WHERE order_status = 'Completed';


-- 2. Monthly Revenue and Profit
SELECT
    YEAR(sale_date) AS Sales_Year,
    MONTH(sale_date) AS Sales_Month,
    SUM(net_amount) AS Monthly_Revenue,
    SUM(gross_profit) AS Monthly_Profit,
    COUNT(*) AS Total_Orders
FROM dbo.sales
WHERE order_status = 'Completed'
GROUP BY YEAR(sale_date), MONTH(sale_date)
ORDER BY Sales_Year, Sales_Month;


-- 3. Category-wise Revenue
SELECT
    p.category AS Product_Category,
    SUM(s.net_amount) AS Total_Revenue,
    SUM(s.gross_profit) AS Total_Profit,
    SUM(s.quantity) AS Total_Quantity_Sold
FROM dbo.sales s
JOIN dbo.products p
    ON s.product_id = p.product_id
WHERE s.order_status = 'Completed'
GROUP BY p.category
ORDER BY Total_Revenue DESC;


-- 4. Top 10 Products by Revenue
SELECT TOP 10
    p.product_id,
    p.product_name,
    p.category,
    SUM(s.quantity) AS Total_Quantity_Sold,
    SUM(s.net_amount) AS Total_Revenue,
    SUM(s.gross_profit) AS Total_Profit
FROM dbo.sales s
JOIN dbo.products p
    ON s.product_id = p.product_id
WHERE s.order_status = 'Completed'
GROUP BY p.product_id, p.product_name, p.category
ORDER BY Total_Revenue DESC;


-- 5. City-wise Revenue
SELECT
    c.city,
    COUNT(DISTINCT s.sale_id) AS Total_Orders,
    SUM(s.net_amount) AS Total_Revenue,
    SUM(s.gross_profit) AS Total_Profit
FROM dbo.sales s
JOIN dbo.customers c
    ON s.customer_id = c.customer_id
WHERE s.order_status = 'Completed'
GROUP BY c.city
ORDER BY Total_Revenue DESC;


-- 6. Customer Segment Analysis
SELECT
    c.customer_segment,
    COUNT(DISTINCT c.customer_id) AS Total_Customers,
    COUNT(s.sale_id) AS Total_Orders,
    SUM(s.net_amount) AS Total_Revenue,
    SUM(s.gross_profit) AS Total_Profit
FROM dbo.customers c
LEFT JOIN dbo.sales s
    ON c.customer_id = s.customer_id
    AND s.order_status = 'Completed'
GROUP BY c.customer_segment
ORDER BY Total_Revenue DESC;


-- 7. Expense Category Analysis
SELECT
    expense_category,
    COUNT(*) AS Total_Expenses,
    SUM(amount) AS Total_Expense_Amount
FROM dbo.expenses
WHERE payment_status = 'Paid'
GROUP BY expense_category
ORDER BY Total_Expense_Amount DESC;


-- 8. Payment Mode Analysis
SELECT
    payment_mode,
    COUNT(*) AS Total_Transactions,
    SUM(amount) AS Total_Transaction_Amount
FROM dbo.transactions
WHERE transaction_status = 'Success'
GROUP BY payment_mode
ORDER BY Total_Transaction_Amount DESC;
GO
