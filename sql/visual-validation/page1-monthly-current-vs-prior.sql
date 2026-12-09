WITH RECURSIVE months(month_num) AS (
    SELECT 1
    UNION ALL
    SELECT month_num + 1
    FROM months
    WHERE month_num < 12
),
monthly_sales AS (
    SELECT
        CAST(strftime('%m', date("Order Date")) AS INTEGER) AS month_num,
        strftime('%Y', date("Order Date")) AS order_year,
        SUM(Sales) AS sales
    FROM Orders
    WHERE date("Order Date") >= '2025-01-01'
      AND date("Order Date") <  '2027-01-01'
    GROUP BY
        CAST(strftime('%m', date("Order Date")) AS INTEGER),
        strftime('%Y', date("Order Date"))
)
SELECT
    m.month_num,
    CASE m.month_num
        WHEN 1 THEN 'Jan' WHEN 2 THEN 'Feb' WHEN 3 THEN 'Mar'
        WHEN 4 THEN 'Apr' WHEN 5 THEN 'May' WHEN 6 THEN 'Jun'
        WHEN 7 THEN 'Jul' WHEN 8 THEN 'Aug' WHEN 9 THEN 'Sep'
        WHEN 10 THEN 'Oct' WHEN 11 THEN 'Nov' WHEN 12 THEN 'Dec'
    END AS "Month Name",
    COALESCE(SUM(CASE WHEN s.order_year = '2026' THEN s.sales END), 0)
        AS "Total Sales",
    COALESCE(SUM(CASE WHEN s.order_year = '2025' THEN s.sales END), 0)
        AS "Sales PY"
FROM months AS m
LEFT JOIN monthly_sales AS s
    ON s.month_num = m.month_num
GROUP BY m.month_num
ORDER BY m.month_num;