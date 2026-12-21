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


-- =====================================================
-- QUERY 4: SALES SUMMARY
-- Purpose: Calculate total sales, revenue and average sale value
-- =====================================================

SELECT
    COUNT(*) AS total_sales,
    SUM(total_amount) AS total_revenue,
    ROUND(AVG(total_amount), 2) AS average_sale_amount
FROM operational.sales;


-- =====================================================
-- QUERY 5: PRODUCT-WISE SALES REPORT
-- Purpose: Calculate quantity sold and revenue per product
-- =====================================================

SELECT
    p.product_name,
    SUM(si.quantity) AS total_quantity_sold,
    SUM(si.quantity * si.unit_price) AS total_revenue
FROM operational.sale_items si


 -- =====================================================
-- QUERY 6: PURCHASE SUMMARY REPORT
-- Purpose: Calculate total purchase amount for each purchase
-- =====================================================

SELECT
    pu.purchase_id,
    pu.purchase_date,
    SUM(pi.quantity * pi.unit_cost) AS purchase_amount
FROM operational.purchases pu


    -- =====================================================
-- QUERY 7: SUPPLIER-WISE PURCHASE REPORT
-- Purpose: Calculate total purchase amount for each supplier
-- =====================================================

SELECT
    s.supplier_name,
    SUM(pi.quantity * pi.unit_cost) AS total_purchase_amount
FROM operational.suppliers s
INNER JOIN operational.purchases pu
    ON s.supplier_id = pu.supplier_id
INNER JOIN operational.purchase_items pi
    ON pu.purchase_id = pi.purchase_id
GROUP BY s.supplier_id, s.supplier_name
ORDER BY total_purchase_amount DESC;


-- =====================================================
-- QUERY 8: BEST-SELLING PRODUCTS REPORT
-- Purpose: Identify products with the highest sales quantity
-- =====================================================

SELECT
    p.product_name,
    SUM(si.quantity) AS total_quantity_sold
FROM operational.sale_items si
INNER JOIN operational.products p
    ON si.product_id = p.product_id
GROUP BY p.product_id, p.product_name
ORDER BY total_quantity_sold DESC;
INNER JOIN operational.purchase_items pi
    ON pu.purchase_id = pi.purchase_id
GROUP BY pu.purchase_id, pu.purchase_date
ORDER BY pu.purchase_date;
