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
