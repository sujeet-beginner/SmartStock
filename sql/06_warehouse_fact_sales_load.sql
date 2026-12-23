
-- =====================================================
-- SmartStock Project
-- Warehouse Sales Fact Table Loading
-- Purpose: Load sales transactions into fact_sales
-- =====================================================

-- Load Sales Fact Table
-- Connect operational sales with sale items
-- Match sales dates with dim_date
-- Match products with dim_product
-- Calculate sales amount

INSERT INTO warehouse.fact_sales (
    date_id,
    product_key,
    quantity_sold,
    unit_price,
    sales_amount
)
SELECT
    dd.date_id,
    dp.product_key,
    si.quantity,
    si.unit_price,
    (si.quantity * si.unit_price) AS sales_amount
FROM operational.sales AS s
INNER JOIN operational.sale_items AS si
    ON s.sale_id = si.sale_id
INNER JOIN warehouse.dim_date AS dd
    ON s.sale_date::date = dd.full_date
INNER JOIN warehouse.dim_product AS dp
    ON si.product_id = dp.product_id;

-- Verify loaded sales records

SELECT *
FROM warehouse.fact_sales
ORDER BY sales_key;

-- =====================================================
-- End of Sales Fact Loading
-- =====================================================
