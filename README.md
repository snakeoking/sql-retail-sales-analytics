# Retail Sales Analytics (SQL)

A self-contained SQL project: schema design, sample data, a reporting view and 12 analytical queries.

**File:** `retail_sales_analytics.sql` (runs top to bottom, no setup needed)
**Dialect:** SQLite 3.25+ (comments show MySQL/PostgreSQL equivalents for date functions)

## Run it online (no install)
1. Open https://sqliteonline.com (choose SQLite)
2. Paste the contents of `retail_sales_analytics.sql`
3. Run. To see a single query's result, run it on its own.

## Schema
`customers` 1—* `orders` 1—* `order_items` *—1 `products`

## Concepts demonstrated
| Concept | Where |
|---|---|
| PK / FK / CHECK / UNIQUE / indexes | Schema section |
| Views | `vw_order_revenue` |
| JOINs, GROUP BY, HAVING | Q1, Q5, Q10, Q11, Q12 |
| CTEs | Q2, Q3, Q4, Q8, Q9, Q12 |
| Window functions (LAG, RANK, NTILE, running SUM) | Q2, Q3, Q4, Q9, Q10, Q12 |
| Subqueries and anti-join | Q6, Q7 |
| CASE and conditional aggregation | Q8, Q9, Q11 |

## Sample findings
- Repeat buyers generate 94.8% of revenue (16 of 20 buying customers)
- Tamil Nadu is the top state at 38.8% of revenue
- Ergonomic Chair is the top product by revenue (479,960)

## Write-up
For this project I built a Retail Sales Analytics database in SQL to practise the skills a data or backend role needs day to day. I started by designing a normalized four-table schema (customers, products, orders, order_items) with primary and foreign keys, CHECK constraints, a UNIQUE email and indexes on join and filter columns. I stored the price at the time of sale in order_items so historical revenue stays correct when product prices change. I then loaded a synthetic dataset of 25 customers, 12 products, 110 orders and 246 order lines.

On top of the schema I created a reusable view, vw_order_revenue, which calculates revenue per order and excludes cancelled orders, so every report uses the same business rule. I wrote twelve analytical queries on it. Multi-table JOINs and GROUP BY produce monthly revenue and state-wise sales. CTEs keep multi-step logic readable. Window functions do the heavier work: LAG for month-over-month growth and the gap between a customer's orders, a running total with a window frame, RANK partitioned by category for top products, and NTILE to split customers into Platinum, Gold, Silver and Bronze tiers. I also used a LEFT JOIN anti-join to find customers who never ordered, a scalar subquery for above-average orders, and conditional aggregation with CASE for cancellation rates and repeat versus one-time buyers.

The results gave clear business insights. Repeat buyers generate about 95 percent of revenue, and Tamil Nadu contributes the largest share of sales. I ran every query and checked the output for errors. Doing this showed me how much SQL can answer without any application code, and it strengthened my understanding of query design, readability and correctness. The full script runs top to bottom in any SQLite environment, with comments explaining the MySQL and PostgreSQL equivalents for date functions.
