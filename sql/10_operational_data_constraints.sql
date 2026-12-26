
-- SmartStock: Operational Data Constraints
-- Purpose: Prevent invalid product data.

-- 1. Add price constraint if it does not already exist.
DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM pg_constraint
        WHERE conname = 'products_unit_price_check'
          AND conrelid = 'operational.products'::regclass
    ) THEN
        ALTER TABLE operational.products
        ADD CONSTRAINT products_unit_price_check
        CHECK (unit_price > 0);
    END IF;
END $$;

-- 2. Add product name constraint if it does not already exist.
DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM pg_constraint
        WHERE conname = 'products_name_not_empty'
          AND conrelid = 'operational.products'::regclass
    ) THEN
        ALTER TABLE operational.products
        ADD CONSTRAINT products_name_not_empty
        CHECK (TRIM(product_name) <> '');
    END IF;
END $$;
