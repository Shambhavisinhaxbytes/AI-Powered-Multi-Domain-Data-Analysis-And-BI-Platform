
USE Business_Intelligence;
GO

-- 1. Transaction Status Summary
SELECT
    transaction_status,
    COUNT(*) AS Total_Transactions,
    SUM(amount) AS Total_Amount
FROM dbo.transactions
GROUP BY transaction_status
ORDER BY Total_Transactions DESC;


-- 2. Duplicate Payment References
SELECT
    payment_reference,
    COUNT(*) AS Occurrence_Count,
    SUM(amount) AS Total_Amount
FROM dbo.transactions
WHERE payment_reference IS NOT NULL
GROUP BY payment_reference
HAVING COUNT(*) > 1
ORDER BY Occurrence_Count DESC;


-- 3. High-Value Transactions
SELECT
    transaction_id,
    sale_id,
    customer_id,
    amount,
    payment_mode,
    transaction_date,
    transaction_status
FROM dbo.transactions
WHERE amount > (
    SELECT AVG(amount) + 3 * STDEV(amount)
    FROM dbo.transactions
)
ORDER BY amount DESC;


-- 4. Multiple Transactions by Same Customer on Same Day
SELECT
    customer_id,
    CAST(transaction_date AS DATE) AS Transaction_Date,
    COUNT(*) AS Transaction_Count,
    SUM(amount) AS Total_Amount
FROM dbo.transactions
GROUP BY
    customer_id,
    CAST(transaction_date AS DATE)
HAVING COUNT(*) >= 5
ORDER BY Transaction_Count DESC;


-- 5. Failed Transactions Summary by Customer
SELECT
    customer_id,
    COUNT(*) AS Failed_Transaction_Count,
    SUM(amount) AS Failed_Transaction_Amount
FROM dbo.transactions
WHERE transaction_status = 'Failed'
GROUP BY customer_id
HAVING COUNT(*) >= 3
ORDER BY Failed_Transaction_Count DESC;
GO
