SELECT
    Category,
    SUM(Sales) AS "Total Sales"
FROM Orders
WHERE date("Order Date") >= '2026-01-01'
  AND date("Order Date") <  '2027-01-01'
GROUP BY Category
ORDER BY "Total Sales" DESC;