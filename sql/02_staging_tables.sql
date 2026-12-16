
-- ============================================
-- SmartStock: Staging Database Tables
-- ============================================

-- 1. Raw Products
CREATE TABLE staging.raw_products (
    raw_product_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    product_name VARCHAR(150),
    category_name VARCHAR(100),
    supplier_name VARCHAR(150),
    unit_price NUMERIC(10,2),
    quantity INTEGER,
    expiry_date DATE,
    imported_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 2. Raw Sales
CREATE TABLE staging.raw_sales (
    raw_sale_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    product_name VARCHAR(150),
    quantity INTEGER,
    unit_price NUMERIC(10,2),
    sale_date TIMESTAMP,
    imported_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 3. Rejected Records
CREATE TABLE staging.rejected_records (
    rejected_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    source_table VARCHAR(100),
    rejected_data JSONB,
    rejection_reason TEXT,
    rejected_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
