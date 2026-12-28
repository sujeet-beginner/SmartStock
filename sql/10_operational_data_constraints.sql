
-- ==========================================
-- SmartStock: Operational Data Constraints
-- Purpose: Prevent invalid operational data
-- ==========================================

-- 1. Product price must be greater than zero.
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


-- 2. Product name cannot be empty or spaces.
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


-- 3. Purchase quantity must be greater than zero.
DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM pg_constraint
        WHERE conname = 'purchase_items_quantity_check'
          AND conrelid = 'operational.purchase_items'::regclass
    ) THEN
        ALTER TABLE operational.purchase_items
        ADD CONSTRAINT purchase_items_quantity_check
        CHECK (quantity > 0);
    END IF;
END $$;


-- 4. Purchase unit cost must be greater than zero.
DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM pg_constraint
        WHERE conname = 'purchase_items_unit_cost_check'
          AND conrelid = 'operational.purchase_items'::regclass
    ) THEN
        ALTER TABLE operational.purchase_items
        ADD CONSTRAINT purchase_items_unit_cost_check
        CHECK (unit_cost > 0);
    END IF;
END $$;
