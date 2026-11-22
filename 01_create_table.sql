-- =====================================================
-- 01_create_table.sql
-- E-commerce Order Leakage and Fulfilment Analysis
-- Creates the raw table. Import the CSV into this table
-- (pgAdmin: right-click amazon_sales > Import/Export Data,
--  Header = on, delimiter = comma).
-- =====================================================

CREATE TABLE amazon_sales (
    Index              INTEGER,
    Order_ID           VARCHAR(50),
    Date               DATE,
    Status             VARCHAR(100),
    Fulfilment         VARCHAR(50),
    Sales_Channel      VARCHAR(100),
    ship_service_level VARCHAR(50),
    Style              VARCHAR(50),
    SKU                VARCHAR(100),
    Category           VARCHAR(100),
    Size               VARCHAR(20),
    ASIN               VARCHAR(20),
    Courier_Status     VARCHAR(100),
    Qty                INTEGER,
    currency           VARCHAR(10),
    Amount             NUMERIC(12,2),
    ship_city          VARCHAR(150),
    ship_state         VARCHAR(100),
    ship_postal_code   VARCHAR(20),
    ship_country       VARCHAR(10),
    promotion_ids      TEXT,
    B2B                BOOLEAN,
    fulfilled_by       VARCHAR(100),
    Unnamed_22         TEXT
);

-- Check after import: expected 128975 rows
SELECT COUNT(*) AS total_rows FROM amazon_sales;
