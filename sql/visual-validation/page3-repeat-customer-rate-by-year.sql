WITH RECURSIVE years(year_num) AS (
    SELECT 2023
    UNION ALL
    SELECT year_num + 1
    FROM years
    WHERE year_num < 2026
),
customer_year_orders AS (
    SELECT DISTINCT
        CAST(strftime('%Y', date("Order Date")) AS INTEGER) AS year_num,
        "Customer ID",
        "Order ID"
    FROM Orders
    WHERE date("Order Date") >= '2023-01-01'
      AND date("Order Date") <  '2027-01-01'
),
customer_year_counts AS (
    SELECT
        year_num,
        "Customer ID",
        COUNT(*) AS order_count
    FROM customer_year_orders
    GROUP BY year_num, "Customer ID"
),
yearly_rates AS (
    SELECT
        year_num,
        1.0 * SUM(CASE WHEN order_count >= 2 THEN 1 ELSE 0 END)
            / NULLIF(COUNT(*), 0) AS repeat_customer_rate
    FROM customer_year_counts
    GROUP BY year_num
)
SELECT
    y.year_num AS "Year",
    COALESCE(r.repeat_customer_rate, 0) AS "Repeat Customer Rate %"
FROM years AS y
LEFT JOIN yearly_rates AS r
    ON r.year_num = y.year_num
ORDER BY y.year_num;