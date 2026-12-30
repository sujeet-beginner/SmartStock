
-- =====================================================
-- SMARTSTOCK
-- Task 14: Warehouse Reconciliation and ETL Fixes
-- Purpose:
-- 1. Add source tracking to fact tables.
-- 2. Load missing purchase records.
-- 3. Remove duplicate sales records.
-- 4. Prevent duplicate ETL loads.
-- 5. Reconcile operational and warehouse data.
--
-- IMPORTANT:
-- This is an execution-history/documentation script.
-- Some UPDATE and DELETE statements use IDs specific
-- to the current project dataset.
-- Do not blindly rerun this entire script.
-- =====================================================


-- =====================================================
-- SECTION 1: PURCHASE FACT TABLE SOURCE TRACKING
-- =====================================================

-- Add operational source ID to purchase fact table.

ALTER TABLE warehouse.fact_purchases
ADD COLUMN source_purchase_item_id INTEGER;


-- Map existing warehouse records to their original
-- operational purchase item IDs.

UPDATE warehouse.fact_purchases
SET source_purchase_item_id =
    CASE purchase_fact_key
        WHEN 1 THEN 2
        WHEN 2 THEN 1
        WHEN 3 THEN 5
        WHEN 4 THEN 4
        WHEN 5 THEN 3
    END
WHERE purchase_fact_key IN (1, 2, 3, 4, 5);


-- Prevent duplicate purchase-item records.

CREATE UNIQUE INDEX IF NOT EXISTS
    idx_fact_purchases_source_item
ON warehouse.fact_purchases (source_purchase_item_id);


-- =====================================================
-- SECTION 2: LOAD MISSING PURCHASE RECORDS
-- =====================================================

INSERT INTO warehouse.fact_purchases (
    date_id,
    product_key,
    supplier_key,
    quantity_purchased,
    unit_cost,
    purchase_amount,
    source_purchase_item_id
)
SELECT
    dd.date_id,
    dp.product_key,
    ds.supplier_key,
    pi.quantity,
    pi.unit_cost,
    (pi.quantity * pi.unit_cost),
    pi.purchase_item_id
FROM operational.purchases p
JOIN operational.purchase_items pi
    ON p.purchase_id = pi.purchase_id
JOIN warehouse.dim_date dd
    ON p.purchase_date = dd.full_date
JOIN warehouse.dim_product dp
    ON pi.product_id = dp.product_id
JOIN warehouse.dim_supplier ds
    ON p.supplier_id = ds.supplier_id
ON CONFLICT (source_purchase_item_id) DO NOTHING;


-- =====================================================
-- SECTION 3: SALES FACT TABLE SOURCE TRACKING
-- =====================================================

-- Add operational source ID to sales fact table.

ALTER TABLE warehouse.fact_sales
ADD COLUMN source_sale_item_id INTEGER;


-- Link the original sales records.

UPDATE warehouse.fact_sales
SET source_sale_item_id =
    CASE sales_key
        WHEN 1 THEN 1
        WHEN 2 THEN 2
    END
WHERE sales_key IN (1, 2);


-- =====================================================
-- SECTION 4: REMOVE DUPLICATE SALES RECORDS
-- =====================================================

-- Remove only the two identified duplicate records.
-- Original operational records are not deleted.

DELETE FROM warehouse.fact_sales
WHERE sales_key IN (3, 4)
  AND source_sale_item_id IS NULL;


-- Prevent duplicate sales-item records.

CREATE UNIQUE INDEX IF NOT EXISTS
    idx_fact_sales_source_item
ON warehouse.fact_sales (source_sale_item_id);


-- =====================================================
-- SECTION 5: PURCHASE RECONCILIATION
-- =====================================================

SELECT
    COUNT(*) AS warehouse_purchase_records,
    SUM(quantity_purchased) AS total_quantity_purchased,
    SUM(purchase_amount) AS total_purchase_amount,
    COUNT(source_purchase_item_id) AS linked_source_records
FROM warehouse.fact_purchases;


-- =====================================================
-- SECTION 6: SALES RECONCILIATION
-- =====================================================

SELECT
    COUNT(*) AS warehouse_sales_records,
    SUM(quantity_sold) AS total_quantity_sold,
    SUM(sales_amount) AS total_sales_amount,
    COUNT(source_sale_item_id) AS linked_source_records
FROM warehouse.fact_sales;


-- =====================================================
-- SECTION 7: FINAL WAREHOUSE SUMMARY
-- =====================================================

SELECT
    'Sales' AS transaction_type,
    COUNT(*) AS total_records,
    SUM(quantity_sold) AS total_quantity,
    SUM(sales_amount) AS total_amount
FROM warehouse.fact_sales

UNION ALL

SELECT
    'Purchases',
    COUNT(*),
    SUM(quantity_purchased),
    SUM(purchase_amount)
FROM warehouse.fact_purchases;


-- =====================================================
-- FINAL VERIFIED RESULTS
--
-- SALES:
-- Records: 2
-- Quantity: 7
-- Amount: 390.00
--
-- PURCHASES:
-- Records: 10
-- Quantity: 162
-- Amount: 7555.00
--
-- Both fact tables reconciled successfully.
-- =====================================================
