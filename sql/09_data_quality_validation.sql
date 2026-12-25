-- =====================================================
-- SmartStock: Data Quality Validation
-- Purpose: Identify invalid and incomplete records
-- =====================================================


-- 1. INVENTORY QUANTITY VALIDATION
-- Check for negative remaining quantity
-- or remaining quantity greater than received quantity

SELECT
    batch_id,
    product_id,
    quantity_received,
    quantity_remaining
FROM operational.inventory_batches
WHERE
    quantity_remaining < 0
    OR quantity_remaining > quantity_received;


-- 2. INVENTORY PRODUCT REFERENCE VALIDATION
-- Find inventory batches whose product does not exist

SELECT
    ib.batch_id,
    ib.product_id
FROM operational.inventory_batches AS ib
LEFT JOIN operational.products AS p
    ON ib.product_id = p.product_id
WHERE p.product_id IS NULL;


-- 3. DUPLICATE PRODUCT VALIDATION
-- Find product names that appear more than once

SELECT
    product_name,
    COUNT(*) AS duplicate_count
FROM operational.products
GROUP BY product_name
HAVING COUNT(*) > 1;


-- 4. MISSING PRODUCT INFORMATION
-- Find products with missing names or prices

SELECT
    product_id,
    product_name,
    unit_price
FROM operational.products
WHERE
    product_name IS NULL
    OR unit_price IS NULL;


-- 5. PRODUCT PRICE VALIDATION
-- Find products with zero or negative prices

SELECT
    product_id,
    product_name,
    unit_price
FROM operational.products
WHERE unit_price <= 0;


-- 6. DUPLICATE SALES VALIDATION
-- Find sale IDs appearing more than once

SELECT
    sale_id,
    COUNT(*) AS duplicate_count
FROM operational.sales
GROUP BY sale_id
HAVING COUNT(*) > 1;


-- 7. SALES AMOUNT VALIDATION
-- Find sales with zero or negative total amounts

SELECT
    sale_id,
    total_amount
FROM operational.sales
WHERE total_amount <= 0;


-- 8. PURCHASE ITEM VALIDATION
-- Find purchase items with zero or negative quantity or unit cost

SELECT
    purchase_item_id,
    purchase_id,
    product_id,
    quantity,
    unit_cost
FROM operational.purchase_items
WHERE
    quantity <= 0
    OR unit_cost <= 0;


-- 9. PURCHASE PRODUCT REFERENCE VALIDATION
-- Find purchase items whose product does not exist

SELECT
    pi.purchase_item_id,
    pi.purchase_id,
    pi.product_id
FROM operational.purchase_items AS pi
LEFT JOIN operational.products AS p
    ON pi.product_id = p.product_id
WHERE p.product_id IS NULL;


-- 10. DUPLICATE PURCHASE ITEM VALIDATION
-- Find purchase item IDs appearing more than once

SELECT
    purchase_item_id,
    COUNT(*) AS duplicate_count
FROM operational.purchase_items
GROUP BY purchase_item_id
HAVING COUNT(*) > 1;


-- 11. MISSING SUPPLIER VALIDATION
-- Find purchases whose supplier does not exist

SELECT
    pu.purchase_id,
    pu.supplier_id
FROM operational.purchases AS pu
LEFT JOIN operational.suppliers AS s
    ON pu.supplier_id = s.supplier_id
WHERE s.supplier_id IS NULL;


-- 12. MISSING SUPPLIER ID VALIDATION
-- Find purchases without a supplier ID

SELECT
    purchase_id,
    supplier_id
FROM operational.purchases
WHERE supplier_id IS NULL;


-- 13. MISSING PURCHASE DATE VALIDATION
-- Find purchases without a purchase date

SELECT
    purchase_id,
    supplier_id,
    purchase_date
FROM operational.purchases
WHERE purchase_date IS NULL;


-- 14. MISSING SALES DATE VALIDATION
-- Find sales without a sale date

SELECT
    sale_id,
    sale_date,
    total_amount
FROM operational.sales
WHERE sale_date IS NULL;
