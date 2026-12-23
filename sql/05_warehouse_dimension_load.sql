
-- =====================================================
-- SmartStock Project
-- Warehouse Dimension Loading
-- Purpose: Load Date and Product Dimensions
-- =====================================================


-- 1. Load Date Dimension
-- Extract unique dates from purchases and sales
-- Transform dates into warehouse dimension attributes

INSERT INTO warehouse.dim_date (
    date_id,
    full_date,
    day,
    month,
    month_name,
    quarter,
    year
)
SELECT
    TO_CHAR(d.full_date, 'YYYYMMDD')::INTEGER,
    d.full_date,
    EXTRACT(DAY FROM d.full_date)::INTEGER,
    EXTRACT(MONTH FROM d.full_date)::INTEGER,
    TRIM(TO_CHAR(d.full_date, 'Month')),
    EXTRACT(QUARTER FROM d.full_date)::INTEGER,
    EXTRACT(YEAR FROM d.full_date)::INTEGER
FROM (
    SELECT purchase_date AS full_date
    FROM operational.purchases

    UNION

    SELECT sale_date::date AS full_date
    FROM operational.sales
) AS d;


-- 2. Load Product Dimension
-- Retrieve product information and category names
-- Generate product_key automatically using identity column

INSERT INTO warehouse.dim_product (
    product_id,
    product_name,
    category_name,
    unit_price
)
SELECT
    p.product_id,
    p.product_name,
    c.category_name,
    p.unit_price
FROM operational.products AS p
INNER JOIN operational.categories AS c
    ON p.category_id = c.category_id;


-- =====================================================
-- SmartStock Project
-- Warehouse Supplier Dimension Loading
-- Purpose: Load supplier information into dim_supplier
-- =====================================================

INSERT INTO warehouse.dim_supplier (
    supplier_id,
    supplier_name,
    contact_person,
    city
)
SELECT
    supplier_id,
    supplier_name,
    contact_person,
    city
FROM operational.suppliers;

-- =====================================================
-- End of Supplier Dimension Loading
-- =====================================================


-- =====================================================
-- End of Warehouse Dimension Loading
-- =====================================================
