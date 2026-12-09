WITH returned_orders AS (
    SELECT DISTINCT "Order ID"
    FROM Returns
    WHERE UPPER(TRIM(Returned)) = 'YES'
),
orders_2026 AS (
    SELECT
        o."Order ID",
        o.Region,
        MAX(CASE WHEN r."Order ID" IS NOT NULL THEN 1 ELSE 0 END) AS is_returned
    FROM Orders AS o
    LEFT JOIN returned_orders AS r
        ON r."Order ID" = o."Order ID"
    WHERE date(o."Order Date") >= '2026-01-01'
      AND date(o."Order Date") <  '2027-01-01'
    GROUP BY o."Order ID", o.Region
)
SELECT
    Region,
    1.0 * SUM(is_returned) / NULLIF(COUNT(*), 0) AS "Return Rate %"
FROM orders_2026
GROUP BY Region
ORDER BY "Return Rate %" DESC;