SELECT
    "Sub-Category",
    SUM(Sales) AS "Total Sales",
    SUM(Profit) AS "Total Profit",
    1.0 * SUM(Profit) / NULLIF(SUM(Sales), 0) AS "Profit Margin %",
    AVG(Discount) AS "Avg Discount %"
FROM Orders
WHERE date("Order Date") >= '2026-01-01'
  AND date("Order Date") <  '2027-01-01'
GROUP BY "Sub-Category"
ORDER BY "Total Profit" ASC;