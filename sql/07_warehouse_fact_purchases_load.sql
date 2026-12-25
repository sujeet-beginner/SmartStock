-- SmartStock Project
-- Load purchase data into warehouse fact table

INSERT INTO warehouse.fact_purchases (
    date_id,
    product_key,
    supplier_key,
    quantity_purchased,
    unit_cost,
    purchase_amount
)
SELECT
    dd.date_id,
    dp.product_key,
    ds.supplier_key,
    pi.quantity,
    pi.unit_cost,
    (pi.quantity * pi.unit_cost) AS purchase_amount
FROM operational.purchases AS p
INNER JOIN operational.purchase_items AS pi
    ON p.purchase_id = pi.purchase_id
INNER JOIN warehouse.dim_date AS dd
    ON p.purchase_date = dd.full_date
INNER JOIN warehouse.dim_product AS dp
    ON pi.product_id = dp.product_id
INNER JOIN warehouse.dim_supplier AS ds
    ON p.supplier_id = ds.supplier_id;


-- Verify loaded purchase records

SELECT *
FROM warehouse.fact_purchases
ORDER BY purchase_fact_key;
