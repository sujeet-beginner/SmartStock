
-- =====================================================
-- SMARTSTOCK PROJECT
-- TASK 15: END-TO-END ETL TESTING
-- =====================================================

-- 1. STAGING ETL PROCESSING VALIDATION

SELECT
    COUNT(r.raw_product_id) AS total_raw_records,
    COUNT(ep.raw_product_id) AS tracked_records,
    SUM(CASE WHEN ep.processing_status = 'PROCESSED'
        THEN 1 ELSE 0 END) AS processed_records,
    SUM(CASE WHEN ep.processing_status = 'REJECTED'
        THEN 1 ELSE 0 END) AS rejected_records,
    SUM(CASE WHEN ep.raw_product_id IS NULL
        THEN 1 ELSE 0 END) AS pending_records
FROM staging.raw_products r
LEFT JOIN staging.etl_processed_records ep
    ON r.raw_product_id = ep.raw_product_id;


-- 2. REJECTED RECORDS VALIDATION

SELECT
    rejected_id,
    source_table,
    rejection_reason,
    rejected_at
FROM staging.rejected_records
ORDER BY rejected_id;


-- 3. PURCHASE-TO-INVENTORY BATCH VALIDATION

SELECT
    COUNT(*) AS total_purchase_items,
    COUNT(b.batch_id) AS inventory_batches_created,
    COUNT(*) - COUNT(b.batch_id) AS missing_batches,
    SUM(pi.quantity) AS total_purchase_quantity,
    SUM(b.quantity_received) AS total_batch_quantity
FROM operational.purchase_items pi
LEFT JOIN operational.inventory_batches b
    ON pi.purchase_item_id = b.purchase_item_id;


-- 4. IDENTIFY PURCHASE ITEMS WITHOUT INVENTORY BATCHES

SELECT
    pi.purchase_item_id,
    pr.product_name,
    pi.quantity,
    p.purchase_date,
    'Missing inventory batch and expiry date' AS issue
FROM operational.purchase_items pi
JOIN operational.purchases p
    ON pi.purchase_id = p.purchase_id
JOIN operational.products pr
    ON pi.product_id = pr.product_id
LEFT JOIN operational.inventory_batches b
    ON pi.purchase_item_id = b.purchase_item_id
WHERE b.batch_id IS NULL;


-- 5. PRODUCT DIMENSION VALIDATION

SELECT
    p.product_id,
    p.product_name,
    dp.product_key
FROM operational.products p
LEFT JOIN warehouse.dim_product dp
    ON p.product_id = dp.product_id
WHERE dp.product_key IS NULL;


-- 6. SUPPLIER DIMENSION VALIDATION

SELECT
    s.supplier_id,
    s.supplier_name
FROM operational.suppliers s
LEFT JOIN warehouse.dim_supplier ds
    ON s.supplier_id = ds.supplier_id
WHERE ds.supplier_key IS NULL;


-- 7. INVENTORY SNAPSHOT VALIDATION
-- Snapshot date: 30 December 2026

SELECT
    dp.product_name,
    COALESCE(SUM(ib.quantity_remaining), 0)
        AS operational_quantity,
    fis.quantity_on_hand AS warehouse_quantity,
    CASE
        WHEN COALESCE(SUM(ib.quantity_remaining), 0)
             = fis.quantity_on_hand
        THEN 'MATCH'
        ELSE 'MISMATCH'
    END AS validation_status
FROM warehouse.dim_product dp
LEFT JOIN operational.inventory_batches ib
    ON dp.product_id = ib.product_id
LEFT JOIN warehouse.fact_inventory_snapshot fis
    ON dp.product_key = fis.product_key
    AND fis.date_id = 20261230
GROUP BY
    dp.product_key,
    dp.product_name,
    fis.quantity_on_hand
ORDER BY dp.product_key;


-- 8. SALES FACT RECONCILIATION

SELECT
    (SELECT COUNT(*) FROM operational.sale_items)
        AS operational_sales,
    (SELECT COUNT(*) FROM warehouse.fact_sales)
        AS warehouse_sales,
    (SELECT SUM(quantity) FROM operational.sale_items)
        AS operational_quantity,
    (SELECT SUM(quantity_sold) FROM warehouse.fact_sales)
        AS warehouse_quantity,
    (SELECT SUM(quantity * unit_price)
        FROM operational.sale_items)
        AS operational_revenue,
    (SELECT SUM(sales_amount) FROM warehouse.fact_sales)
        AS warehouse_revenue;


-- 9. PURCHASE FACT RECONCILIATION

SELECT
    (SELECT COUNT(*) FROM operational.purchase_items)
        AS operational_purchase_items,
    (SELECT COUNT(*) FROM warehouse.fact_purchases)
        AS warehouse_purchase_records,
    (SELECT SUM(quantity) FROM operational.purchase_items)
        AS operational_quantity,
    (SELECT SUM(quantity_purchased)
        FROM warehouse.fact_purchases)
        AS warehouse_quantity,
    (SELECT SUM(quantity * unit_cost)
        FROM operational.purchase_items)
        AS operational_purchase_amount,
    (SELECT SUM(purchase_amount)
        FROM warehouse.fact_purchases)
        AS warehouse_purchase_amount;


-- 10. SOURCE-TO-WAREHOUSE LINKAGE VALIDATION

SELECT
    'SALES' AS fact_type,
    COUNT(*) AS total_records,
    COUNT(source_sale_item_id) AS linked_records,
    COUNT(*) - COUNT(source_sale_item_id)
        AS unlinked_records
FROM warehouse.fact_sales

UNION ALL

SELECT
    'PURCHASES',
    COUNT(*),
    COUNT(source_purchase_item_id),
    COUNT(*) - COUNT(source_purchase_item_id)
FROM warehouse.fact_purchases;


-- END OF TASK 15
