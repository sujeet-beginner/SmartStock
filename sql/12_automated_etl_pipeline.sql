-- =====================================================
-- SMARTSTOCK
-- TASK 12: AUTOMATED ETL PIPELINE
-- =====================================================

-- 1. Add purchase cost to staging table
ALTER TABLE staging.raw_products
ADD COLUMN IF NOT EXISTS unit_cost NUMERIC;


-- 2. Create ETL tracking table
CREATE TABLE IF NOT EXISTS staging.etl_processed_records (
    raw_product_id INTEGER PRIMARY KEY,
    processing_status VARCHAR(20) NOT NULL,
    processed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT valid_processing_status
        CHECK (
            processing_status IN ('PROCESSED', 'REJECTED')
        )
);


-- 3. Register previously processed records
INSERT INTO staging.etl_processed_records
    (raw_product_id, processing_status)
VALUES
    (1, 'PROCESSED'),
    (2, 'PROCESSED'),
    (3, 'PROCESSED'),
    (4, 'PROCESSED'),
    (5, 'REJECTED'),
    (6, 'REJECTED')
ON CONFLICT (raw_product_id) DO NOTHING;


-- 4. Create automated ETL stored procedure
CREATE OR REPLACE PROCEDURE staging.process_raw_products()
LANGUAGE plpgsql
AS $$
DECLARE
    rec staging.raw_products%ROWTYPE;

    v_product_id INTEGER;
    v_supplier_id INTEGER;
    v_purchase_id INTEGER;
    v_purchase_item_id INTEGER;

    v_reason TEXT;
BEGIN

    FOR rec IN
        SELECT rp.*
        FROM staging.raw_products rp
        LEFT JOIN staging.etl_processed_records ep
            ON rp.raw_product_id = ep.raw_product_id
        WHERE ep.raw_product_id IS NULL
        ORDER BY rp.raw_product_id
    LOOP

        v_reason := NULL;

        -- Validate product name
        IF rec.product_name IS NULL
           OR TRIM(rec.product_name) = '' THEN
            v_reason := 'Product name is missing';

        -- Validate supplier name
        ELSIF rec.supplier_name IS NULL
           OR TRIM(rec.supplier_name) = '' THEN
            v_reason := 'Supplier name is missing';

        -- Validate selling price
        ELSIF rec.unit_price IS NULL
           OR rec.unit_price <= 0 THEN
            v_reason := 'Invalid product selling price';

        -- Validate purchase cost
        ELSIF rec.unit_cost IS NULL
           OR rec.unit_cost <= 0 THEN
            v_reason := 'Invalid purchase cost';

        -- Validate quantity
        ELSIF rec.quantity IS NULL
           OR rec.quantity <= 0 THEN
            v_reason := 'Invalid product quantity';

        -- Validate expiry date
        ELSIF rec.expiry_date IS NULL
           OR rec.expiry_date < CURRENT_DATE THEN
            v_reason := 'Invalid or expired product';

        END IF;


        -- Find product ID
        IF v_reason IS NULL THEN
            SELECT product_id
            INTO v_product_id
            FROM operational.products
            WHERE LOWER(TRIM(product_name)) =
                  LOWER(TRIM(rec.product_name))
            LIMIT 1;

            IF v_product_id IS NULL THEN
                v_reason := 'Product not found';
            END IF;
        END IF;


        -- Find supplier ID
        IF v_reason IS NULL THEN
            SELECT supplier_id
            INTO v_supplier_id
            FROM operational.suppliers
            WHERE LOWER(TRIM(supplier_name)) =
                  LOWER(TRIM(rec.supplier_name))
            LIMIT 1;

            IF v_supplier_id IS NULL THEN
                v_reason := 'Supplier not found';
            END IF;
        END IF;


        -- Save invalid records
        IF v_reason IS NOT NULL THEN

            INSERT INTO staging.rejected_records
                (source_table, rejected_data, rejection_reason)
            VALUES
                ('staging.raw_products', TO_JSONB(rec), v_reason);

            INSERT INTO staging.etl_processed_records
                (raw_product_id, processing_status)
            VALUES
                (rec.raw_product_id, 'REJECTED');

            CONTINUE;

        END IF;


        -- Load valid records
        BEGIN

            INSERT INTO operational.purchases
                (supplier_id, purchase_date)
            VALUES
                (v_supplier_id,
                 COALESCE(rec.imported_at::date, CURRENT_DATE))
            RETURNING purchase_id INTO v_purchase_id;


            INSERT INTO operational.purchase_items
                (purchase_id, product_id, quantity, unit_cost)
            VALUES
                (v_purchase_id, v_product_id,
                 rec.quantity, rec.unit_cost)
            RETURNING purchase_item_id INTO v_purchase_item_id;


            INSERT INTO operational.inventory_batches
                (product_id, purchase_item_id,
                 quantity_received, quantity_remaining,
                 batch_date, expiry_date)
            VALUES
                (v_product_id, v_purchase_item_id,
                 rec.quantity, rec.quantity,
                 CURRENT_DATE, rec.expiry_date);


            INSERT INTO staging.etl_processed_records
                (raw_product_id, processing_status)
            VALUES
                (rec.raw_product_id, 'PROCESSED');


        EXCEPTION WHEN OTHERS THEN

            v_reason := SQLERRM;

            INSERT INTO staging.rejected_records
                (source_table, rejected_data, rejection_reason)
            VALUES
                ('staging.raw_products', TO_JSONB(rec), v_reason);

            INSERT INTO staging.etl_processed_records
                (raw_product_id, processing_status)
            VALUES
                (rec.raw_product_id, 'REJECTED');

        END;

    END LOOP;

END;
$$;


-- 5. ETL processing summary report
SELECT
    processing_status,
    COUNT(*) AS total_records
FROM staging.etl_processed_records
GROUP BY processing_status
ORDER BY processing_status;

-- =====================================================
-- END OF TASK 12
-- =====================================================