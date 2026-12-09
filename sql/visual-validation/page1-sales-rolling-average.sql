WITH RECURSIVE calendar(month_start) AS (
    SELECT date('2023-01-01')
    UNION ALL
    SELECT date(month_start, '+1 month')
    FROM calendar
    WHERE month_start < date('2026-12-01')
),
monthly_sales AS (
    SELECT
        date("Order Date", 'start of month') AS month_start,
        SUM(Sales) AS sales
    FROM Orders
    WHERE date("Order Date") >= '2023-01-01'
      AND date("Order Date") <  '2027-01-01'
    GROUP BY date("Order Date", 'start of month')
),
series AS (
    SELECT
        c.month_start,
        COALESCE(s.sales, 0) AS sales
    FROM calendar AS c
    LEFT JOIN monthly_sales AS s
        ON s.month_start = c.month_start
),
rolling AS (
    SELECT
        month_start,
        sales,
        SUM(sales) OVER (
            ORDER BY month_start
            ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
        ) AS trailing_3m_sales
    FROM series
)
SELECT
    month_start AS "Month",
    sales AS "Total Sales",
    trailing_3m_sales / 3.0 AS "Sales 3M Rolling Avg"
FROM rolling
ORDER BY month_start;