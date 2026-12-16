-- ============================================
-- SmartStock: Operational Database Tables
-- ============================================

-- 1. Categories
CREATE TABLE operational.categories (
    category_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL UNIQUE,
    description VARCHAR(255)
);

-- 2. Suppliers
CREATE TABLE operational.suppliers (
    supplier_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    supplier_name VARCHAR(150) NOT NULL,
    contact_person VARCHAR(100),
    phone VARCHAR(20),
    email VARCHAR(150),
    city VARCHAR(100),
    CONSTRAINT uq_supplier_name UNIQUE (supplier_name)
);

-- 3. Products
CREATE TABLE operational.products (
    product_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    product_name VARCHAR(150) NOT NULL,
    category_id INTEGER NOT NULL,
    unit_price NUMERIC(10,2) NOT NULL,
    FOREIGN KEY (category_id)
        REFERENCES operational.categories(category_id)
);

-- 4. Purchases
CREATE TABLE operational.purchases (
    purchase_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    supplier_id INTEGER NOT NULL,
    purchase_date DATE NOT NULL DEFAULT CURRENT_DATE,
    FOREIGN KEY (supplier_id)
        REFERENCES operational.suppliers(supplier_id)
);

-- 5. Purchase Items
CREATE TABLE operational.purchase_items (
    purchase_item_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    purchase_id INTEGER NOT NULL,
    product_id INTEGER NOT NULL,
    quantity INTEGER NOT NULL,
    unit_cost NUMERIC(10,2) NOT NULL,
    FOREIGN KEY (purchase_id)
        REFERENCES operational.purchases(purchase_id),
    FOREIGN KEY (product_id)
        REFERENCES operational.products(product_id)
);

-- 6. Inventory Batches
CREATE TABLE operational.inventory_batches (
    batch_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    product_id INTEGER NOT NULL,
    purchase_item_id INTEGER NOT NULL,
    quantity_received INTEGER NOT NULL,
    quantity_remaining INTEGER NOT NULL,
    batch_date DATE NOT NULL DEFAULT CURRENT_DATE,
    expiry_date DATE NOT NULL,
    FOREIGN KEY (product_id)
        REFERENCES operational.products(product_id),
    FOREIGN KEY (purchase_item_id)
        REFERENCES operational.purchase_items(purchase_item_id)
);

-- 7. Sales
CREATE TABLE operational.sales (
    sale_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    sale_date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    total_amount NUMERIC(10,2) NOT NULL DEFAULT 0
);

-- 8. Sale Items
CREATE TABLE operational.sale_items (
    sale_item_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    sale_id INTEGER NOT NULL,
    product_id INTEGER NOT NULL,
    quantity INTEGER NOT NULL,
    unit_price NUMERIC(10,2) NOT NULL,
    FOREIGN KEY (sale_id)
        REFERENCES operational.sales(sale_id),
    FOREIGN KEY (product_id)
        REFERENCES operational.products(product_id)
);

-- 9. Sale Batch Allocations
CREATE TABLE operational.sale_batch_allocations (
    allocation_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    sale_item_id INTEGER NOT NULL,
    batch_id INTEGER NOT NULL,
    quantity_allocated INTEGER NOT NULL,
    FOREIGN KEY (sale_item_id)
        REFERENCES operational.sale_items(sale_item_id),
    FOREIGN KEY (batch_id)
        REFERENCES operational.inventory_batches(batch_id)
);