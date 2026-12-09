SELECT
    Category,
    1.0 * SUM(Profit) / NULLIF(SUM(Sales), 0) AS "Profit Margin %"
FROM Orders
WHERE date("Order Date") >= '2026-01-01'
  AND date("Order Date") <  '2027-01-01'
GROUP BY Category
ORDER BY "Profit Margin %" DESC;