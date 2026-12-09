WITH banded_orders AS (
    SELECT
        Sales,
        Profit,
        CASE
            WHEN Discount = 0 THEN '0%'
            WHEN Discount > 0 AND Discount <= 0.20 THEN '1–20%'
            WHEN Discount > 0.20 AND Discount <= 0.40 THEN '21–40%'
            WHEN Discount > 0.40 THEN '>40%'
        END AS "Discount Band",
        CASE
            WHEN Discount = 0 THEN 1
            WHEN Discount > 0 AND Discount <= 0.20 THEN 2
            WHEN Discount > 0.20 AND Discount <= 0.40 THEN 3
            WHEN Discount > 0.40 THEN 4
        END AS "Discount Band Order"
    FROM Orders
    WHERE date("Order Date") >= '2026-01-01'
      AND date("Order Date") <  '2027-01-01'
)
SELECT
    "Discount Band",
    "Discount Band Order",
    1.0 * SUM(Profit) / NULLIF(SUM(Sales), 0) AS "Profit Margin %"
FROM banded_orders
WHERE "Discount Band" IS NOT NULL
GROUP BY "Discount Band", "Discount Band Order"
ORDER BY "Discount Band Order";