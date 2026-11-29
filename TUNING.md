# Slow-query tuning with EXPLAIN (MySQL 8.0)

A real before/after tuning exercise on this project's schema. Run on MySQL
8.0.46 (local), database loaded with the project schema plus
`generate_demo_data.sql` — 200 customers, 100 products, 5,000 orders,
19,939 order items. (The shipped 4-row sample was not loaded for this run;
at this volume it is immaterial to the plan.)

## The slow query

90-day revenue by category — the kind of reporting query a dashboard runs
every day. It filters `Orders` by status and date, then joins the line items:

```sql
SELECT
    P.category,
    SUM(OI.quantity * OI.unit_price_paid) AS revenue_90d,
    SUM(OI.quantity) AS units_sold
FROM Orders O
JOIN Order_Items OI ON O.order_id = OI.order_id
JOIN Products P ON OI.product_id = P.product_id
WHERE O.order_status = 'Shipped'
  AND O.order_date >= DATE_SUB(NOW(), INTERVAL 90 DAY)
GROUP BY P.category
ORDER BY revenue_90d DESC;
```

## EXPLAIN — before (no index on the filtered columns)

```
O : type = ALL,  key = NULL, rows = 5000, filtered = 3.33%
    Extra = Using where; Using temporary; Using filesort
OI: type = ref,  key = order_id, rows = 4
P : type = eq_ref, key = PRIMARY, rows = 1
```

`EXPLAIN ANALYZE` confirmed it: `Table scan on O (rows=5000)`, the filter
then keeping 2,007 of the 5,000 orders. Total time ~34 ms.

**Diagnosis:** `Orders` had indexes only on `order_id` (PK) and
`customer_id` (FK). Nothing covered the two columns in the `WHERE` clause,
so MySQL read every order and threw ~60% away. The joins themselves were
already efficient — `Order_Items.order_id` (FK index) and `Products`
(PK) — so the scan on `Orders` was the whole problem.

## The fix — one composite index

Equality column first, range column second:

```sql
CREATE INDEX idx_orders_status_date ON Orders (order_status, order_date);
```

(`order_status = 'Shipped'` is an equality match; `order_date >= ...` is
the range. InnoDB also stores the PK `order_id` in every secondary index,
so this index covers everything the query needs from `Orders`.)

## EXPLAIN — after

```
O : type = range, key = idx_orders_status_date, key_len = 208,
    rows = 2007, filtered = 100.00%
    Extra = Using where; Using index; Using temporary; Using filesort
OI: type = ref,  key = order_id, rows = 4   (unchanged)
P : type = eq_ref, key = PRIMARY, rows = 1  (unchanged)
```

`EXPLAIN ANALYZE` after: `Covering index range scan on O using
idx_orders_status_date over (order_status = 'Shipped' AND order_date >= ...)`
— 2,007 rows read instead of 5,000.

| | Before | After |
|---|---|---|
| Access on `Orders` | Full table scan (`ALL`) | Covering index range scan (`range`) |
| Rows examined on `Orders` | 5,000 | 2,007 |
| `filtered` | 3.33% | 100.00% |
| Key used | none | `idx_orders_status_date` |

## Honest caveat

Total query time barely moved (~34 ms → ~35 ms) at this data volume: the
join, temp table and filesort dominate once the rows are found. The win is
in rows examined and in how the cost scales — at 500k orders the same query
would still scan only the matching ~40% instead of the whole table — and the
index also speeds every other status/date-filtered query in the project,
including the 30-day subquery inside `vw_low_stock_alert`.

## How to reproduce

```bash
mysql -u <user> -p -e "CREATE DATABASE ecommerce;"
mysql -u <user> -p ecommerce < schema.sql
mysql -u <user> -p ecommerce < data_inserts.sql
mysql -u <user> -p ecommerce < generate_demo_data.sql
mysql -u <user> -p ecommerce -e "EXPLAIN <query above>;"
mysql -u <user> -p ecommerce -e \
  "CREATE INDEX idx_orders_status_date ON Orders (order_status, order_date);"
mysql -u <user> -p ecommerce -e "EXPLAIN <query above>;"
```
