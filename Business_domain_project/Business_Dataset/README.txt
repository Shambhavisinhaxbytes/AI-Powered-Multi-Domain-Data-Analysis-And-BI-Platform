BUSINESS INTELLIGENCE DATASET (fully synthetic; names, phones, GSTINs and emails are invented)
Period: 2024-01-01 to 2026-12-31. Money in INR (no symbol in data). UTF-8, comma separated, CRLF, header row, blank = NULL.

ROW COUNTS
  customers.csv: 1000
  products.csv: 100
  sales.csv: 10000
  transactions.csv: 10454
  vendors.csv: 200
  expenses.csv: 3000

COLUMNS (suggested SQL types)
IDs: VARCHAR(12). Text: VARCHAR(100). Money: DECIMAL(14,2). Dates: DATE. transaction_date: DATETIME2(0). Phone and GSTIN: VARCHAR(20).

customers: customer_id (PK), customer_name, gender, email (some blank), phone, city, state, customer_segment (Regular/Premium/Business), signup_date
vendors: vendor_id (PK), vendor_name, vendor_type (Product Supplier/Service Provider), vendor_category, contact_person, email, phone, gstin (blank = unregistered), city, state, onboarding_date, vendor_status
products: product_id (PK), product_name, category, vendor_id (FK supplier), unit_price (before GST), unit_cost, gst_rate_pct (simplified illustrative rates), stock_quantity, reorder_level
sales: sale_id (PK), customer_id (FK), product_id (FK), sale_date, quantity, unit_price, discount_pct, net_amount (after discount, before GST), gst_amount, total_amount (net + GST), cost_amount, gross_profit (net - cost; 0 if not Completed), sales_channel, order_status (Completed/Returned/Cancelled)
transactions: transaction_id (PK), sale_id (FK), customer_id (FK), merchant_id (FK to vendors.vendor_id: supplier of the product sold), payment_reference (blank for Cash on Delivery), amount (= sales.total_amount), payment_mode, transaction_date, transaction_status (Success/Failed/Refunded), failure_reason (Failed only), test_scenario
expenses: expense_id (PK), vendor_id (FK; blank for Salaries), expense_date, expense_category, description, amount, city, state, payment_mode, payment_status (Paid/Pending), approved_by (some blank)

RELATIONSHIPS
customers 1-N sales; products 1-N sales; vendors 1-N products; sales 1-N transactions; customers 1-N transactions; vendors 1-N transactions; vendors 1-N expenses

ANALYSIS RULES
Revenue = SUM(net_amount) where order_status = 'Completed'.
Net profit = SUM(gross_profit) - SUM(expenses.amount). Expenses exclude product purchase cost (already in cost_amount).
City/state analysis of sales: join sales to customers.
Do not sum transactions.amount for revenue: it includes failed attempts, refunds and duplicates.

FRAUD TEST CASES (test_scenario; blank = no injected case)
DUPLICATE_TRANSACTION: same sale, reference and amount recorded twice within 3 minutes.
REPEATED_REFERENCE: one payment_reference used for two different sales.
HIGH_VALUE: unusually large bulk order.
VELOCITY_BURST: one customer, 6 payments in under an hour at odd hours, some failed.
These are test labels, NOT confirmed fraud. Exclude this column from model inputs. Some large Business orders are deliberately unlabelled, and normal retry failures and refunds also exist.

IMPORT ORDER (SSMS)
1 customers, 2 vendors, 3 products, 4 sales, 5 transactions, 6 expenses
Create tables with the types above, then for each file:
BULK INSERT dbo.customers FROM 'C:\data\customers.csv' WITH (FORMAT='CSV', FIRSTROW=2, ROWTERMINATOR='0x0d0a', CODEPAGE='65001', KEEPNULLS);
(SQL Server 2017 or later.) If using the Import Flat File wizard, check the suggested types and allow NULLs for blank columns.
Do not make payment_reference UNIQUE.
