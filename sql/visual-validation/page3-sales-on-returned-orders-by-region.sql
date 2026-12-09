WITH returned_orders AS (
    SELECT DISTINCT "Order ID"
    FROM Returns
    WHERE UPPER(TRIM(Returned)) = 'YES'
)
SELECT
    o.Region,
    SUM(o.Sales) AS "Sales on Returned Orders"
FROM Orders AS o
WHERE date(o."Order Date") >= '2026-01-01'
  AND date(o."Order Date") <  '2027-01-01'
  AND EXISTS (
      SELECT 1
      FROM returned_orders AS r
      WHERE r."Order ID" = o."Order ID"
  )
GROUP BY o.Region
ORDER BY "Sales on Returned Orders" DESC;