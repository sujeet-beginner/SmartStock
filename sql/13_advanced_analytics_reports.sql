
-- =====================================================
-- SMARTSTOCK
-- Task 13: Advanced SQL Analytics and Reporting
-- Description: Business reports using the data warehouse
-- =====================================================


-- -----------------------------------------------------
-- REPORT 1: MONTHLY SALES PERFORMANCE
-- Purpose: Analyze monthly sales quantity and revenue.
-- -----------------------------------------------------

SELECT
    d.year,
    d.month,
    d.month_name,
    SUM(f.quantity_sold) AS total_quantity_sold,
    SUM(f.sales_amount) AS total_revenue,
    COUNT(*) AS total_sales_records
FROM warehouse.fact_sales f
JOIN warehouse.dim_date d
    ON f.date_id = d.date_id
GROUP BY
    d.year,
    d.month,
    d.month_name
ORDER BY
    d.year,
    d.month;


-- -----------------------------------------------------
-- REPORT 2: SUPPLIER-WISE PURCHASE ANALYSIS
-- Purpose: Analyze purchase quantity and expenditure
--          for each supplier.
-- -----------------------------------------------------

SELECT
    s.supplier_name,
    s.city,
    SUM(f.quantity_purchased) AS total_quantity_purchased,
    SUM(f.purchase_amount) AS total_purchase_amount,
    COUNT(*) AS total_purchase_records
FROM warehouse.fact_purchases f
JOIN warehouse.dim_supplier s
    ON f.supplier_key = s.supplier_key
GROUP BY
    s.supplier_name,
    s.city
ORDER BY
    total_purchase_amount DESC;


-- -----------------------------------------------------
-- REPORT 3: PRODUCT-WISE INVENTORY ANALYSIS
-- Purpose: Analyze the latest inventory snapshot,
--          expired stock, near-expiry stock and safe stock.
-- -----------------------------------------------------

SELECT
    d.full_date AS snapshot_date,
    p.product_name,
    p.category_name,
    f.quantity_on_hand,
    f.quantity_expired,
    f.quantity_near_expiry,
    (
        f.quantity_on_hand
        - f.quantity_expired
        - f.quantity_near_expiry
    ) AS safe_stock
FROM warehouse.fact_inventory_snapshot f
JOIN warehouse.dim_product p
    ON f.product_key = p.product_key
JOIN warehouse.dim_date d
    ON f.date_id = d.date_id
WHERE d.full_date = (
    SELECT MAX(full_date)
    FROM warehouse.dim_date
    WHERE date_id IN (
        SELECT date_id
        FROM warehouse.fact_inventory_snapshot
    )
)
ORDER BY f.quantity_on_hand DESC;


-- -----------------------------------------------------
-- REPORT 4: EXPIRY RISK ANALYSIS
-- Purpose: Identify expired, near-expiry and safe
--          inventory batches.
-- -----------------------------------------------------

SELECT
    b.batch_id,
    p.product_name,
    b.quantity_received,
    b.quantity_remaining,
    b.batch_date,
    b.expiry_date,
    CURRENT_DATE - b.expiry_date AS days_past_expiry,
    CASE
        WHEN b.expiry_date < CURRENT_DATE
            THEN 'EXPIRED'
        WHEN b.expiry_date <= CURRENT_DATE + 30
            THEN 'NEAR EXPIRY'
        ELSE 'SAFE'
    END AS expiry_status
FROM operational.inventory_batches b
JOIN operational.products p
    ON b.product_id = p.product_id
WHERE b.quantity_remaining > 0
ORDER BY b.expiry_date ASC;


-- -----------------------------------------------------
-- REPORT 5: SALES AND PURCHASE PERFORMANCE
-- Purpose: Compare sales revenue and purchase
--          expenditure. This is NOT a profit calculation.
-- -----------------------------------------------------

SELECT
    'Sales' AS transaction_type,
    COUNT(*) AS total_records,
    SUM(quantity_sold) AS total_quantity,
    SUM(sales_amount) AS total_amount
FROM warehouse.fact_sales

UNION ALL

SELECT
    'Purchases' AS transaction_type,
    COUNT(*) AS total_records,
    SUM(quantity_purchased) AS total_quantity,
    SUM(purchase_amount) AS total_amount
FROM warehouse.fact_purchases;


-- =====================================================
-- END OF TASK 13
-- =====================================================
