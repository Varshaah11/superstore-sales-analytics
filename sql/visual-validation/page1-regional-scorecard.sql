WITH returned_orders AS (
    SELECT DISTINCT "Order ID"
    FROM Returns
    WHERE UPPER(TRIM(Returned)) = 'YES'
),
order_level AS (
    SELECT
        o."Order ID",
        o.Region,
        p."Regional Manager",
        strftime('%Y', date(o."Order Date")) AS order_year,
        SUM(o.Sales) AS order_sales,
        SUM(o.Profit) AS order_profit,
        MAX(CASE WHEN r."Order ID" IS NOT NULL THEN 1 ELSE 0 END) AS is_returned
    FROM Orders AS o
    LEFT JOIN People AS p
        ON p.Region = o.Region
    LEFT JOIN returned_orders AS r
        ON r."Order ID" = o."Order ID"
    WHERE date(o."Order Date") >= '2025-01-01'
      AND date(o."Order Date") <  '2027-01-01'
    GROUP BY
        o."Order ID",
        o.Region,
        p."Regional Manager",
        strftime('%Y', date(o."Order Date"))
)
SELECT
    Region,
    "Regional Manager",
    SUM(CASE WHEN order_year = '2026' THEN order_sales ELSE 0 END)
        AS "Total Sales",
    1.0 * (
        SUM(CASE WHEN order_year = '2026' THEN order_sales ELSE 0 END)
        - SUM(CASE WHEN order_year = '2025' THEN order_sales ELSE 0 END)
    ) / NULLIF(
        SUM(CASE WHEN order_year = '2025' THEN order_sales ELSE 0 END),
        0
    ) AS "Sales YoY %",
    1.0 * SUM(CASE WHEN order_year = '2026' THEN order_profit ELSE 0 END)
        / NULLIF(
            SUM(CASE WHEN order_year = '2026' THEN order_sales ELSE 0 END),
            0
        ) AS "Profit Margin %",
    1.0 * SUM(
        CASE WHEN order_year = '2026' AND is_returned = 1 THEN 1 ELSE 0 END
    ) / NULLIF(
        SUM(CASE WHEN order_year = '2026' THEN 1 ELSE 0 END),
        0
    ) AS "Return Rate %"
FROM order_level
GROUP BY Region, "Regional Manager"
ORDER BY Region, "Regional Manager";