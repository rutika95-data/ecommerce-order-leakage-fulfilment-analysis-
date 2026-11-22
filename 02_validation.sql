-- =====================================================
-- 02_validation.sql
-- Checks on the RAW table (amazon_sales) before cleaning.
-- Run each query separately.
-- =====================================================

-- 1. Size, date range and distinct orders
-- Expected: 128975 rows, 2022-03-31 to 2022-06-29
SELECT COUNT(*)                AS total_rows,
       COUNT(DISTINCT order_id) AS distinct_order_ids,
       MIN(date)               AS first_date,
       MAX(date)               AS last_date
FROM amazon_sales;

-- 2. Missing values in key columns
-- Expected: amount about 7,795 missing; city and state about 33 missing
SELECT
    COUNT(*)                                        AS total_rows,
    COUNT(*) FILTER (WHERE order_id   IS NULL)      AS missing_order_id,
    COUNT(*) FILTER (WHERE date       IS NULL)      AS missing_date,
    COUNT(*) FILTER (WHERE status     IS NULL)      AS missing_status,
    COUNT(*) FILTER (WHERE fulfilment IS NULL)      AS missing_fulfilment,
    COUNT(*) FILTER (WHERE category   IS NULL)      AS missing_category,
    COUNT(*) FILTER (WHERE size       IS NULL)      AS missing_size,
    COUNT(*) FILTER (WHERE qty        IS NULL)      AS missing_qty,
    COUNT(*) FILTER (WHERE amount     IS NULL)      AS missing_amount,
    COUNT(*) FILTER (WHERE ship_city  IS NULL)      AS missing_city,
    COUNT(*) FILTER (WHERE ship_state IS NULL)      AS missing_state
FROM amazon_sales;

-- 3. Repeated Order IDs (normal: one order can have several items)
SELECT order_id, COUNT(*) AS times_repeated
FROM amazon_sales
GROUP BY order_id
HAVING COUNT(*) > 1
ORDER BY times_repeated DESC
LIMIT 20;

-- 4. True duplicate order lines (same order, SKU, size, status, amount)
SELECT order_id, sku, size, status, amount, COUNT(*) AS copies
FROM amazon_sales
GROUP BY order_id, sku, size, status, amount
HAVING COUNT(*) > 1
ORDER BY copies DESC;

-- 5. How many duplicates in total?
-- Expected: 128975 total rows, 128969 unique rows (6 duplicates)
SELECT COUNT(*) AS total_rows FROM amazon_sales;

SELECT COUNT(*) AS unique_rows
FROM (
    SELECT DISTINCT order_id, sku, size, status, amount
    FROM amazon_sales
) AS t;

-- 6. Strange values
-- Negative numbers (should be 0 rows)
SELECT COUNT(*) AS negative_amounts FROM amazon_sales WHERE amount < 0;
SELECT COUNT(*) AS negative_qty     FROM amazon_sales WHERE qty < 0;

-- Zero values (cancelled orders often have qty = 0)
SELECT COUNT(*) AS zero_amounts FROM amazon_sales WHERE amount = 0;
SELECT COUNT(*) AS zero_qty     FROM amazon_sales WHERE qty = 0;

-- 7. Every distinct status and its count (13 statuses expected)
SELECT status, COUNT(*) AS rows_count
FROM amazon_sales
GROUP BY status
ORDER BY rows_count DESC;

-- 8. Status versus courier status
-- Shows that "Unshipped" mostly lines up with Cancelled and Pending
SELECT status,
       COALESCE(courier_status, 'NULL') AS courier_status,
       COUNT(*) AS rows_count
FROM amazon_sales
GROUP BY status, courier_status
ORDER BY status, courier_status;

-- 9. How many cancelled rows have no amount?
SELECT COUNT(*) AS cancelled_rows,
       COUNT(*) FILTER (WHERE amount IS NULL) AS cancelled_without_amount,
       ROUND(100.0 * COUNT(*) FILTER (WHERE amount IS NULL) / COUNT(*), 1) AS pct_without_amount
FROM amazon_sales
WHERE status = 'Cancelled';

-- 10. Column data types of the raw table
SELECT column_name, data_type
FROM information_schema.columns
WHERE table_schema = 'public'
  AND table_name = 'amazon_sales'
ORDER BY ordinal_position;
