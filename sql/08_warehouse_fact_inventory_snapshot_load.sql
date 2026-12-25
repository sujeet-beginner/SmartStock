INSERT INTO warehouse.fact_inventory_snapshot (
    date_id,
    product_key,
    quantity_on_hand,
    quantity_expired,
    quantity_near_expiry
)
SELECT
    20261226,
    dp.product_key,
    COALESCE(SUM(ib.quantity_remaining), 0),
    COALESCE(
        SUM(
            CASE
                WHEN ib.expiry_date < DATE '2026-12-26'
                THEN ib.quantity_remaining
                ELSE 0
            END
        ),
        0
    ),
    COALESCE(
        SUM(
            CASE
                WHEN ib.expiry_date >= DATE '2026-12-26'
                 AND ib.expiry_date <= DATE '2026-12-26' + 30
                THEN ib.quantity_remaining
                ELSE 0
            END
        ),
        0
    )
FROM warehouse.dim_product AS dp
LEFT JOIN operational.inventory_batches AS ib
    ON dp.product_id = ib.product_id
WHERE NOT EXISTS (
    SELECT 1
    FROM warehouse.fact_inventory_snapshot AS fis
    WHERE fis.date_id = 20261226
      AND fis.product_key = dp.product_key
)
GROUP BY
    dp.product_key,
    dp.product_name
ORDER BY
    dp.product_key;
