USE Business_Intelligence;
GO

IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = 'FK_sales_customers')
ALTER TABLE dbo.sales
ADD CONSTRAINT FK_sales_customers
FOREIGN KEY (customer_id) REFERENCES dbo.customers(customer_id);
GO

IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = 'FK_sales_products')
ALTER TABLE dbo.sales
ADD CONSTRAINT FK_sales_products
FOREIGN KEY (product_id) REFERENCES dbo.products(product_id);
GO

IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = 'FK_transactions_sales')
ALTER TABLE dbo.transactions
ADD CONSTRAINT FK_transactions_sales
FOREIGN KEY (sale_id) REFERENCES dbo.sales(sale_id);
GO

IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = 'FK_transactions_customers')
ALTER TABLE dbo.transactions
ADD CONSTRAINT FK_transactions_customers
FOREIGN KEY (customer_id) REFERENCES dbo.customers(customer_id);
GO

IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = 'FK_transactions_vendors')
ALTER TABLE dbo.transactions
ADD CONSTRAINT FK_transactions_vendors
FOREIGN KEY (merchant_id) REFERENCES dbo.vendors(vendor_id);
GO

IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = 'FK_expenses_vendors')
ALTER TABLE dbo.expenses
ADD CONSTRAINT FK_expenses_vendors
FOREIGN KEY (vendor_id) REFERENCES dbo.vendors(vendor_id);
GO