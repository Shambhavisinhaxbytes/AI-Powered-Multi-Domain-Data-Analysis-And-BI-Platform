USE Business_Intelligence;
GO

ALTER TABLE dbo.sales
ALTER COLUMN customer_id NVARCHAR(50) NOT NULL;
GO

ALTER TABLE dbo.sales
ALTER COLUMN product_id VARCHAR(7) NOT NULL;
GO

ALTER TABLE dbo.transactions
ALTER COLUMN sale_id VARCHAR(50) NOT NULL;
GO

ALTER TABLE dbo.transactions
ALTER COLUMN customer_id NVARCHAR(50) NOT NULL;
GO

ALTER TABLE dbo.transactions
ALTER COLUMN merchant_id NVARCHAR(50) NOT NULL;
GO

ALTER TABLE dbo.expenses
ALTER COLUMN vendor_id NVARCHAR(50) NULL;
GO