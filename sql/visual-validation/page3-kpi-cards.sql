WITH returned_orders AS (
    SELECT DISTINCT "Order ID" FROM Returns WHERE UPPER(TRIM(Returned)) = 'YES'
),
orders_2026 AS (            -- one row per ORDER (not per order + customer)
    SELECT o."Order ID",
           MIN(date(o."Order Date")) AS order_date,
           MIN(date(o."Ship Date"))  AS ship_date,
           MAX(CASE WHEN r."Order ID" IS NOT NULL THEN 1 ELSE 0 END) AS is_returned
    FROM Orders AS o
    LEFT JOIN returned_orders AS r ON r."Order ID" = o."Order ID"
    WHERE date(o."Order Date") >= '2026-01-01' AND date(o."Order Date") < '2027-01-01'
    GROUP BY o."Order ID"
),
customer_order_counts AS (  -- one row per CUSTOMER
    SELECT "Customer ID", COUNT(DISTINCT "Order ID") AS order_count
    FROM Orders
    WHERE date("Order Date") >= '2026-01-01' AND date("Order Date") < '2027-01-01'
    GROUP BY "Customer ID"
)
SELECT
    (SELECT 1.0 * SUM(is_returned) / COUNT(*) FROM orders_2026)          AS "Return Rate %",
    (SELECT 1.0 * SUM(order_count >= 2) / COUNT(*) FROM customer_order_counts)
                                                                          AS "Repeat Customer Rate %",
    (SELECT AVG(julianday(ship_date) - julianday(order_date)) FROM orders_2026)
                                                                          AS "Avg Days to Ship per Order";
