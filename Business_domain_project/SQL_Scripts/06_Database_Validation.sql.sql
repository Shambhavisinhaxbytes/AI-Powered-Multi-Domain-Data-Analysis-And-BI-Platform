USE Business_Intelligence;
GO

-- 1. Total Records in All Tables
SELECT
    t.name AS Table_Name,
    SUM(p.rows) AS Total_Records
FROM sys.tables t
JOIN sys.partitions p
    ON t.object_id = p.object_id
WHERE p.index_id IN (0,1)
GROUP BY t.name
ORDER BY t.name;


-- 2. Primary Keys Check
SELECT
    t.name AS Table_Name,
    k.name AS Primary_Key
FROM sys.tables t
LEFT JOIN sys.key_constraints k
    ON t.object_id = k.parent_object_id
    AND k.type = 'PK'
ORDER BY t.name;


-- 3. Foreign Keys Check
SELECT
    name AS Foreign_Key,
    OBJECT_NAME(parent_object_id) AS Child_Table,
    OBJECT_NAME(referenced_object_id) AS Parent_Table
FROM sys.foreign_keys
ORDER BY Child_Table;


-- 4. Duplicate Primary IDs Check
SELECT 'customers' AS Table_Name, customer_id AS Duplicate_ID
FROM dbo.customers
GROUP BY customer_id
HAVING COUNT(*) > 1

UNION ALL

SELECT 'vendors', vendor_id
FROM dbo.vendors
GROUP BY vendor_id
HAVING COUNT(*) > 1

UNION ALL

SELECT 'products', product_id
FROM dbo.products
GROUP BY product_id
HAVING COUNT(*) > 1

UNION ALL

SELECT 'sales', sale_id
FROM dbo.sales
GROUP BY sale_id
HAVING COUNT(*) > 1

UNION ALL

SELECT 'transactions', transaction_id
FROM dbo.transactions
GROUP BY transaction_id
HAVING COUNT(*) > 1

UNION ALL

SELECT 'expenses', expense_id
FROM dbo.expenses
GROUP BY expense_id
HAVING COUNT(*) > 1;

SELECT
    (SELECT COUNT(*) FROM dbo.customers WHERE customer_name IS NULL) AS Missing_Customer_Names,
    (SELECT COUNT(*) FROM dbo.products WHERE product_name IS NULL) AS Missing_Product_Names,
    (SELECT COUNT(*) FROM dbo.sales WHERE net_amount IS NULL) AS Missing_Sale_Amounts,
    (SELECT COUNT(*) FROM dbo.transactions WHERE amount IS NULL) AS Missing_Transaction_Amounts,
    (SELECT COUNT(*) FROM dbo.vendors WHERE vendor_name IS NULL) AS Missing_Vendor_Names,
    (SELECT COUNT(*) FROM dbo.expenses WHERE amount IS NULL) AS Missing_Expense_Amounts;
GO