-- =====================================================
-- PROJECT: SmartStock - Inventory & Expiry Management
-- TASK: End-to-End ETL Workflow
-- DATABASE: smartstock_db
-- =====================================================

-- ETL stands for:
-- E = Extract
-- T = Transform
-- L = Load

-- This workflow demonstrates:
-- 1. Extracting incoming product data into staging.
-- 2. Validating incoming records.
-- 3. Identifying and storing rejected records.
-- 4. Loading valid data into operational tables.
-- 5. Loading inventory snapshots into the data warehouse.

-- IMPORTANT:
-- The INSERT statements in this file represent the
-- workflow already executed during project development.
-- Do not blindly rerun them, as duplicate records
-- may be created.


-- =====================================================
-- SECTION 1: EXTRACT - INCOMING RAW PRODUCT DATA
-- =====================================================

-- Check how many records are present in staging.

SELECT COUNT(*) AS total_records
FROM staging.raw_products;

-- Display incoming product records.

SELECT *
FROM staging.raw_products
ORDER BY raw_product_id;


-- =====================================================
-- SECTION 2: TRANSFORM - VALIDATE INCOMING RECORDS
-- =====================================================

-- Identify valid product records.
-- A valid product must have:
-- 1. A selling price greater than zero.
-- 2. A quantity greater than zero.

SELECT
    raw_product_id,
    product_name,
    category_name,
    supplier_name,
    unit_price,
    quantity,
    expiry_date
FROM staging.raw_products
WHERE unit_price > 0
  AND quantity > 0
ORDER BY raw_product_id;


-- Identify invalid product records.

SELECT
    raw_product_id,
    product_name,
    unit_price,
    quantity
FROM staging.raw_products
WHERE unit_price <= 0
   OR quantity <= 0
ORDER BY raw_product_id;


-- =====================================================
-- SECTION 3: STORE REJECTED RECORDS
-- =====================================================

-- Store invalid product records in the rejected_records table.
-- Preserve the original data in JSONB format.

INSERT INTO staging.rejected_records
    (source_table, rejected_data, rejection_reason)

SELECT
    'raw_products',

    jsonb_build_object(
        'raw_product_id', raw_product_id,
        'product_name', product_name,
        'category_name', category_name,
        'supplier_name', supplier_name,
        'unit_price', unit_price,
        'quantity', quantity,
        'expiry_date', expiry_date
    ),

    CASE
        WHEN unit_price <= 0 AND quantity <= 0
            THEN 'Invalid price and quantity'

        WHEN unit_price <= 0
            THEN 'Invalid product price'

        WHEN quantity <= 0
            THEN 'Invalid product quantity'
    END

FROM staging.raw_products

WHERE unit_price <= 0
   OR quantity <= 0;


-- =====================================================
-- SECTION 4: MATCH VALID RECORDS WITH OPERATIONAL DATA
-- =====================================================

-- Check whether valid products already exist
-- in the operational products table.

SELECT
    product_id,
    product_name,
    category_id,
    unit_price
FROM operational.products
WHERE product_name IN ('Milk', 'Cheese', 'Butter', 'Juice')
ORDER BY product_id;


-- Check whether the required suppliers exist.

SELECT
    supplier_id,
    supplier_name
FROM operational.suppliers
WHERE supplier_name IN (
    'Fresh Dairy Distributors',
    'ABC Beverages'
)
ORDER BY supplier_id;


-- Retrieve historical purchase costs for existing products.

SELECT
    p.product_name,
    s.supplier_name,
    pu.purchase_date,
    pi.quantity,
    pi.unit_cost
FROM operational.purchase_items pi

JOIN operational.products p
    ON pi.product_id = p.product_id

JOIN operational.purchases pu
    ON pi.purchase_id = pu.purchase_id

JOIN operational.suppliers s
    ON pu.supplier_id = s.supplier_id

ORDER BY p.product_name, pu.purchase_date;


-- =====================================================
-- SECTION 5: LOAD DATA INTO OPERATIONAL TABLES
-- =====================================================

-- STEP 1: Create a purchase for Fresh Dairy Distributors.

INSERT INTO operational.purchases
    (supplier_id, purchase_date)
VALUES
    (1, '2026-12-30');

-- STEP 2: Insert purchased products for purchase_id = 3.

INSERT INTO operational.purchase_items
    (purchase_id, product_id, quantity, unit_cost)
VALUES
    (3, 1, 20, 25),
    (3, 2, 10, 100),
    (3, 4, 15, 45);


-- STEP 3: Create inventory batches for these products.

INSERT INTO operational.inventory_batches
    (product_id, purchase_item_id, quantity_received,
     quantity_remaining, batch_date, expiry_date)
VALUES
    (1, 11, 20, 20, '2026-12-30', '2027-01-15'),
    (2, 12, 10, 10, '2026-12-30', '2027-02-15'),
    (4, 13, 15, 15, '2026-12-30', '2027-01-20');


-- STEP 4: Create a purchase for ABC Beverages.

INSERT INTO operational.purchases
    (supplier_id, purchase_date)
VALUES
    (2, '2026-12-30');

-- STEP 5: Insert Juice purchase details.

INSERT INTO operational.purchase_items
    (purchase_id, product_id, quantity, unit_cost)
VALUES
    (4, 3, 12, 40);


-- STEP 6: Create the Juice inventory batch.

INSERT INTO operational.inventory_batches
    (product_id, purchase_item_id, quantity_received,
     quantity_remaining, batch_date, expiry_date)
VALUES
    (3, 14, 12, 12, '2026-12-30', '2027-03-15');


-- STEP 7: Verify the newly created inventory batches.

SELECT
    p.product_name,
    s.supplier_name,
    pi.quantity,
    pi.unit_cost,
    b.quantity_received,
    b.quantity_remaining,
    b.batch_date,
    b.expiry_date
FROM operational.inventory_batches b

JOIN operational.products p
    ON b.product_id = p.product_id

JOIN operational.purchase_items pi
    ON b.purchase_item_id = pi.purchase_item_id

JOIN operational.purchases pu
    ON pi.purchase_id = pu.purchase_id

JOIN operational.suppliers s
    ON pu.supplier_id = s.supplier_id

WHERE b.batch_date = '2026-12-30'

ORDER BY p.product_name;


-- =====================================================
-- SECTION 6: LOAD INVENTORY SNAPSHOT INTO DATA WAREHOUSE
-- =====================================================

-- STEP 1: Add the snapshot date to the date dimension.

INSERT INTO warehouse.dim_date
    (date_id, full_date, day, month, month_name, quarter, year)
VALUES
    (20261230, '2026-12-30', 30, 12, 'December', 4, 2026);


-- STEP 2: Calculate inventory quantities for each product.

SELECT
    p.product_id,
    p.product_name,

    COALESCE(SUM(b.quantity_remaining), 0)
        AS quantity_on_hand,

    COALESCE(
        SUM(
            CASE
                WHEN b.expiry_date < DATE '2026-12-30'
                THEN b.quantity_remaining
                ELSE 0
            END
        ), 0
    ) AS quantity_expired,

    COALESCE(
        SUM(
            CASE
                WHEN b.expiry_date >= DATE '2026-12-30'
                 AND b.expiry_date <= DATE '2026-12-30' + 30
                THEN b.quantity_remaining
                ELSE 0
            END
        ), 0
    ) AS quantity_near_expiry

FROM operational.products p

LEFT JOIN operational.inventory_batches b
    ON p.product_id = b.product_id

GROUP BY
    p.product_id,
    p.product_name

ORDER BY p.product_id;


-- STEP 3: Load the calculated inventory snapshot into the fact table.

INSERT INTO warehouse.fact_inventory_snapshot
    (date_id, product_key, quantity_on_hand,
     quantity_expired, quantity_near_expiry)

SELECT
    20261230,
    dp.product_key,

    COALESCE(SUM(b.quantity_remaining), 0),

    COALESCE(
        SUM(
            CASE
                WHEN b.expiry_date < DATE '2026-12-30'
                THEN b.quantity_remaining
                ELSE 0
            END
        ), 0
    ),

    COALESCE(
        SUM(
            CASE
                WHEN b.expiry_date >= DATE '2026-12-30'
                 AND b.expiry_date <= DATE '2026-12-30' + 30
                THEN b.quantity_remaining
                ELSE 0
            END
        ), 0
    )

FROM operational.products p

JOIN warehouse.dim_product dp
    ON p.product_id = dp.product_id

LEFT JOIN operational.inventory_batches b
    ON p.product_id = b.product_id

GROUP BY
    dp.product_key,
    p.product_id,
    p.product_name

ORDER BY p.product_id;


-- STEP 4: Verify the loaded inventory snapshot.

SELECT
    fis.snapshot_key,
    dd.full_date,
    dp.product_name,
    fis.quantity_on_hand,
    fis.quantity_expired,
    fis.quantity_near_expiry

FROM warehouse.fact_inventory_snapshot fis

JOIN warehouse.dim_date dd
    ON fis.date_id = dd.date_id

JOIN warehouse.dim_product dp
    ON fis.product_key = dp.product_key

WHERE fis.date_id = 20261230

ORDER BY dp.product_key;


-- =====================================================
-- SECTION 7: FINAL ETL VERIFICATION
-- =====================================================

-- Count incoming product records.

SELECT COUNT(*) AS total_raw_products
FROM staging.raw_products;


-- Count rejected product records.

SELECT COUNT(*) AS total_rejected_records
FROM staging.rejected_records;


-- Count operational inventory batches created
-- during this ETL exercise.

SELECT COUNT(*) AS total_new_batches
FROM operational.inventory_batches
WHERE batch_date = DATE '2026-12-30';


-- Verify the final warehouse inventory snapshot.

SELECT
    COUNT(*) AS total_products,
    SUM(quantity_on_hand) AS total_quantity_on_hand,
    SUM(quantity_expired) AS total_expired_quantity,
    SUM(quantity_near_expiry) AS total_near_expiry_quantity
FROM warehouse.fact_inventory_snapshot
WHERE date_id = 20261230;


-- =====================================================
-- END OF END-TO-END ETL WORKFLOW
-- =====================================================
