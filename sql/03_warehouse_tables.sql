
-- SmartStock Project
-- File: 03_warehouse_tables.sql
-- Purpose: Create Data Warehouse Tables

-- 1. Date Dimension
CREATE TABLE warehouse.dim_date (
    date_id INTEGER PRIMARY KEY,
    full_date DATE NOT NULL,
    day INTEGER,
    month INTEGER,
    month_name VARCHAR(20),
    quarter INTEGER,
    year INTEGER
);

-- 2. Product Dimension
CREATE TABLE warehouse.dim_product (
    product_key INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    product_id INTEGER NOT NULL,
    product_name VARCHAR(150) NOT NULL,
    category_name VARCHAR(100),
    unit_price NUMERIC(10,2)
);

-- 3. Supplier Dimension
CREATE TABLE warehouse.dim_supplier (
    supplier_key INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    supplier_id INTEGER NOT NULL,
    supplier_name VARCHAR(150) NOT NULL,
    contact_person VARCHAR(100),
    city VARCHAR(100)
);

-- 4. Sales Fact Table
CREATE TABLE warehouse.fact_sales (
    sales_key INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    date_id INTEGER NOT NULL,
    product_key INTEGER NOT NULL,
    quantity_sold INTEGER NOT NULL,
    unit_price NUMERIC(10,2) NOT NULL,
    sales_amount NUMERIC(12,2) NOT NULL,
    FOREIGN KEY (date_id)
        REFERENCES warehouse.dim_date(date_id),
    FOREIGN KEY (product_key)
        REFERENCES warehouse.dim_product(product_key)
);

-- 5. Purchases Fact Table
CREATE TABLE warehouse.fact_purchases (
    purchase_fact_key INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    date_id INTEGER NOT NULL,
    product_key INTEGER NOT NULL,
    supplier_key INTEGER NOT NULL,
    quantity_purchased INTEGER NOT NULL,
    unit_cost NUMERIC(10,2) NOT NULL,
    purchase_amount NUMERIC(12,2) NOT NULL,
    FOREIGN KEY (date_id)
        REFERENCES warehouse.dim_date(date_id),
    FOREIGN KEY (product_key)
        REFERENCES warehouse.dim_product(product_key),
    FOREIGN KEY (supplier_key)
        REFERENCES warehouse.dim_supplier(supplier_key)
);

-- 6. Inventory Snapshot Fact Table
CREATE TABLE warehouse.fact_inventory_snapshot (
    snapshot_key INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    date_id INTEGER NOT NULL,
    product_key INTEGER NOT NULL,
    quantity_on_hand INTEGER NOT NULL,
    quantity_expired INTEGER NOT NULL DEFAULT 0,
    quantity_near_expiry INTEGER NOT NULL DEFAULT 0,
    FOREIGN KEY (date_id)
        REFERENCES warehouse.dim_date(date_id),
    FOREIGN KEY (product_key)
        REFERENCES warehouse.dim_product(product_key)
);
