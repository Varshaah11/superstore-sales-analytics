WITH order_ship_days AS (
    SELECT
        "Order ID",
        "Ship Mode",
        MIN(date("Order Date")) AS order_date,
        MIN(date("Ship Date")) AS ship_date
    FROM Orders
    WHERE date("Order Date") >= '2026-01-01'
      AND date("Order Date") <  '2027-01-01'
    GROUP BY "Order ID", "Ship Mode"
)
SELECT
    "Ship Mode",
    AVG(julianday(ship_date) - julianday(order_date))
        AS "Avg Days to Ship per Order"
FROM order_ship_days
GROUP BY "Ship Mode"
ORDER BY "Avg Days to Ship per Order";