# E-commerce Order Leakage and Fulfilment Analysis

**PostgreSQL + Power BI | Amazon.in seller order data, April to June 2022**

![Dashboard](images/dashboard.png)

## Project Overview

This project analyses where an online fashion seller loses orders to cancellation, return and failed delivery. It uses 128,975 raw order lines from public Amazon.in seller data.

I followed the workflow an analyst uses inside a company: define the business problem first, clean and validate the data in PostgreSQL, and then answer the business questions in a one-page Power BI dashboard.

The business scenario (an operations team asking where orders are lost) is my own framing for this exercise. The data itself is a public dataset.

## My Thinking Process

I wrote the business problem before touching the data, so every step traces back to one question: where is the business losing orders, and where should it act first?

I also worked with the raw file instead of a pre-cleaned version, because it has real data quality problems that I had to understand before trusting any number:

- 13 overlapping order statuses (for example "Shipped", "Shipped - Delivered to Buyer" and "Shipped - Returned to Seller")
- A separate courier status column with its own labels
- Missing amounts, mostly on cancelled orders
- Duplicate order lines
- The data starts on 31 March, so March is only a partial month

A large part of the work was deciding what each status really means and grouping them into outcomes a manager can use.

## Business Problem

About 15.9% of this seller's order lines end in cancellation or return/failure. Each lost order wastes ad spend, packing and shipping effort, and blocks stock that another customer could have bought. Leadership has no clear view of where the loss is concentrated, so fixes are not targeted.

## Business Questions Answered

The Power BI dashboard answers these questions:

1. What share of orders end as delivered, cancelled, returned or failed, pending, or shipped with no final update?
2. Is the leakage rate different for Amazon-fulfilled and Merchant-fulfilled orders?
3. Which states and categories lose the most revenue?
4. Is leakage getting better or worse from April to June?
5. What should the operations team do first?

## Key Findings

All figures below are shown on the Power BI dashboard.

| Finding | Result |
|---|---|
| Leakage (cancelled + returned/failed) | 20,444 of 128,969 order lines (15.9%) |
| Non-leakage rate | 84.1% (includes orders with no final delivery status) |
| Confirmed delivered | 28,769 lines (22.3%) |
| Shipped with no final update | 78,817 lines (61.1%) |
| Recorded revenue at risk | At least ₹8.31M of ₹78.59M recorded sales (about 10.6%) |
| Merchant-fulfilled leakage | 22.9% |
| Amazon-fulfilled leakage | 12.8% |
| Top states by leaked revenue | Maharashtra ₹1.28M, Karnataka ₹0.96M, Uttar Pradesh ₹0.79M, Telangana ₹0.73M, Tamil Nadu ₹0.66M |
| Monthly leakage rate | April 16.4%, May 15.7%, June 15.4% |

- Set and kurta have the highest leaked revenue (₹4.2M and ₹2.2M).
- Leakage stayed in a narrow band from April to June, so it looks like a steady problem and not a one-time spike. Recent orders may still be cancelled or returned later, so June's rate could change.

## Data Source

- Public Amazon.in seller sales dataset from Kaggle: [add dataset name and link]
- File used: `Amazon_Sale_Data.csv`, 128,975 rows and 24 columns
- Period: 31 March 2022 to 29 June 2022 (only 31 March falls in March, so the monthly view starts in April)
- Licence: [add the licence shown on the dataset page]

The raw data file is not included in this repository. Download it from the link above.

## Tools and Tech Stack

| Tool | Purpose |
|---|---|
| PostgreSQL / pgAdmin | Data import, validation and cleaning |
| SQL | Subquery, window function (`ROW_NUMBER`), `CASE WHEN`, `COUNT FILTER` |
| Power BI Desktop | One-page interactive dashboard |
| DAX | Measures for order lines, leakage rate and leaked revenue |
| GitHub | Version control and publishing |

## Core Concepts Demonstrated

- **Data validation:** NULL checks, duplicate detection, date range and value checks, and row-count reconciliation before and after cleaning
- **Status standardization:** grouping 13 raw statuses into 5 business outcomes with a `CASE` statement
- **Deduplication:** `ROW_NUMBER() OVER (PARTITION BY ...)` to remove duplicate order lines
- **Conditional counts:** `COUNT(*) FILTER (WHERE ...)` to count missing values per column
- **Business analysis in Power BI:** leakage by fulfilment, state, category and month using DAX measures and charts
- **BI design:** DAX measures, slicers, and a one-page dashboard with key insights

## Project Workflow

**Step 1: Business problem.** Defined the problem, the questions and the metric (leakage rate = cancelled + returned/failed order lines divided by all order lines).

**Step 2: Import and validate.** Loaded the CSV into PostgreSQL (128,975 rows) and checked NULLs, duplicates, the date range and every distinct status value.

**Step 3: Clean.** Built the `amazon_clean` table: grouped statuses into 5 outcomes, kept only the columns needed, and removed 6 duplicate order lines (128,975 to 128,969 rows). Row counts and totals were checked after cleaning.

**Step 4: Dashboard.** Built a one-page Power BI dashboard from `amazon_clean`, with key insights.

## Understanding the Status Columns

| Raw status | Grouped outcome |
|---|---|
| Shipped - Delivered to Buyer | Delivered |
| Cancelled | Cancelled |
| Shipped - Returned to Seller, Shipped - Returning to Seller, Shipped - Rejected by Buyer, Shipped - Lost in Transit, Shipped - Damaged | Returned/Failed |
| Pending, Pending - Waiting for Pick Up | Pending |
| Shipped, Shipped - Picked Up, Shipped - Out for Delivery, Shipping | Shipped (no final update) |

"Shipped" on its own only means the parcel left the warehouse, so I did not count it as a successful delivery. The courier status "Unshipped" mostly lines up with Cancelled and Pending orders.

## Dashboard Structure

One page, built from the `amazon_clean` table:

- **Header:** title, subtitle and two slicers (Category and Fulfilment)
- **Cards:** Orders Lines, Total Sales, Leaked Revenue, Leakage Rate, Non-Leakage Rate
- **Charts:** order outcomes, leakage by fulfilment, leakage rate by month, top 5 states by leaked revenue, leaked revenue by category
- **Text box:** key insights

## Sample SQL: Checking Missing Values

```sql
SELECT
    COUNT(*)                                   AS total_rows,
    COUNT(*) FILTER (WHERE order_id IS NULL)   AS missing_order_id,
    COUNT(*) FILTER (WHERE amount   IS NULL)   AS missing_amount
FROM amazon_sales;
```

## Sample SQL: Grouping Statuses and Removing Duplicates

```sql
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
```

## Sample DAX

```dax
Total_Orders = COUNTROWS(amazon_clean)

Leaked_Orders =
CALCULATE(COUNTROWS(amazon_clean),
          amazon_clean[order_outcome] IN {"Cancelled", "Returned/Failed"})

Leakage_Rate = DIVIDE([Leaked_Orders], [Total_Orders])

Leaked_Revenue =
CALCULATE(SUM(amazon_clean[amount]),
          amazon_clean[order_outcome] IN {"Cancelled", "Returned/Failed"})
```

## Recommendations

These are options to test, not proven causes.

- Review stock sync and pickup capacity for Merchant-fulfilled orders, since they leak the most.
- Start fixes in the states that lose the most revenue: Maharashtra, Karnataka and Uttar Pradesh.
- Record the cancellation reason from now on, so the next analysis can explain why orders are lost and not only where.
- Track the Merchant leakage rate weekly to check whether fixes work.

## Limitations

- The data covers about three months, so it cannot show long-term trends or yearly seasonality.
- Many cancelled orders have no amount, so recorded leaked revenue is understated.
- Each row is an order line (one ordered item), not a whole order. The file has about 120,000 distinct Order IDs. I counted order lines throughout so every rate uses the same basis.
- "Shipped" with no final update is the largest group (61.1%), so the true delivery success rate is not known.
- State names were not standardized in the cleaning script.
- The data shows where leakage happens, not why.

## Repository Structure

```
ecommerce-order-leakage-fulfilment-analysis/
├── README.md
├── sql/
│   ├── 01_create_table.sql
│   ├── 02_validation.sql
│   └── 03_clean.sql
├── powerbi/
│   └── ecommerce_order_leakage_fulfilment.pbix
└── images/
    └── dashboard.png
```

## How to Reproduce This Project

1. Download the dataset from Kaggle (link above).
2. Create a PostgreSQL database and run `sql/01_create_table.sql`.
3. Import the CSV into the `amazon_sales` table (pgAdmin: Import/Export Data, Header on, comma delimiter).
4. Run `sql/02_validation.sql` to check NULLs, duplicates and the date range.
5. Run `sql/03_clean.sql` to build `amazon_clean`.
6. Open the Power BI file, point it to your PostgreSQL database (`amazon_clean`), and refresh.
7. Review the dashboard and the measures to see how the findings above were produced.

## Connect

I am an entry-level data analyst building SQL and Power BI projects.

- Name: [your name]
- LinkedIn: [your LinkedIn link]
- GitHub: [your GitHub link]
