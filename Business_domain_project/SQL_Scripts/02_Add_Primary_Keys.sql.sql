USE Business_Intelligence;

ALTER TABLE dbo.customers
ADD CONSTRAINT PK_customers
PRIMARY KEY (customer_id);

ALTER TABLE dbo.vendors
ADD CONSTRAINT PK_vendors
PRIMARY KEY (vendor_id);