-- =========================================
-- QUERY 1: EXPIRY MONITORING REPORT
-- Purpose: Find batches expiring within 7 days
-- =========================================

SELECT
    ib.batch_id,
    p.product_name,
    ib.quantity_remaining,
    ib.expiry_date,
    ib.expiry_date - CURRENT_DATE AS days_until_expiry
FROM operational.inventory_batches ib
INNER JOIN operational.products p
    ON ib.product_id = p.product_id
WHERE ib.quantity_remaining > 0
    AND ib.expiry_date BETWEEN CURRENT_DATE AND CURRENT_DATE + 7
ORDER BY ib.expiry_date;


-- =====================================================
-- QUERY 2: CURRENT STOCK REPORT
-- Purpose: Display total available stock for every product
-- =====================================================

SELECT
    p.product_name,
    COALESCE(SUM(ib.quantity_remaining), 0) AS total_stock
FROM operational.products p
LEFT JOIN operational.inventory_batches ib
    ON p.product_id = ib.product_id
GROUP BY p.product_id, p.product_name
ORDER BY p.product_name;


-- =====================================================
-- QUERY 3: LOW-STOCK REPORT
-- Purpose: Identify products with 10 or fewer units
-- =====================================================

SELECT
    p.product_name,
    COALESCE(SUM(ib.quantity_remaining), 0) AS total_stock
FROM operational.products p
LEFT JOIN operational.inventory_batches ib
    ON p.product_id = ib.product_id
GROUP BY p.product_id, p.product_name
HAVING COALESCE(SUM(ib.quantity_remaining), 0) <= 10
ORDER BY total_stock ASC;
