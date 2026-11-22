-- =====================================================
-- 03_clean.sql
-- Builds amazon_clean from amazon_sales:
--   * removes duplicate order lines (ROW_NUMBER)
--   * groups 13 raw statuses into 5 business outcomes (CASE)
--   * keeps only the columns needed for the analysis
-- How to run: first run the CREATE TABLE statement below,
-- then run each reconciliation check separately.
-- =====================================================

DROP TABLE IF EXISTS amazon_clean;

CREATE TABLE amazon_clean AS
SELECT
    order_id,
    date AS order_date,
    sku,
    fulfilment,
    category,
    size,
    INITCAP(TRIM(ship_city)) AS ship_city,
    ship_state,
    qty,
    amount,
    CASE
        WHEN status ILIKE 'Cancelled' THEN 'Cancelled'
        WHEN status ILIKE '%Delivered to Buyer%' THEN 'Delivered'
        WHEN status ILIKE '%Returned%' OR status ILIKE '%Returning%'
          OR status ILIKE '%Rejected%' OR status ILIKE '%Lost%'
          OR status ILIKE '%Damaged%' THEN 'Returned/Failed'
        WHEN status ILIKE 'Pending%' THEN 'Pending'
        ELSE 'Shipped (no final update)'
    END AS order_outcome
FROM (
    SELECT *,
           ROW_NUMBER() OVER (
               PARTITION BY order_id, sku, size, status, amount
               ORDER BY index
           ) AS rn
    FROM amazon_sales
) AS t
WHERE rn = 1;

-- -----------------------------------------------------
-- Reconciliation checks (run each separately)
-- -----------------------------------------------------

-- 1. Row count. Expected: 128969 (128975 raw minus 6 duplicates)
SELECT COUNT(*) AS clean_rows FROM amazon_clean;

-- 2. Outcomes should add up to 128969
-- Expected: Shipped (no final update) 78817, Delivered 28769,
--           Cancelled 18329, Returned/Failed 2115, Pending 939
SELECT order_outcome, COUNT(*) AS total_orders
FROM amazon_clean
GROUP BY order_outcome
ORDER BY total_orders DESC;

-- 3. Amount totals. Expected: about 121177 rows with an amount,
--    total sales about 78,590,043
SELECT COUNT(*)                   AS total_rows,
       COUNT(amount)              AS rows_with_amount,
       ROUND(SUM(amount))         AS total_sales_amount,
       SUM(qty)                   AS total_quantity
FROM amazon_clean;
