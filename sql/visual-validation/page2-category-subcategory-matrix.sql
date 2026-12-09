WITH filtered_orders AS (
    SELECT Category, "Sub-Category", Sales, Profit
    FROM Orders
    WHERE date("Order Date") >= '2026-01-01'
      AND date("Order Date") <  '2027-01-01'
),
subcategory_metrics AS (
    SELECT
        Category,
        "Sub-Category",
        SUM(Sales) AS "Total Sales",
        SUM(Profit) AS "Total Profit",
        1.0 * SUM(Profit) / NULLIF(SUM(Sales), 0) AS "Profit Margin %"
    FROM filtered_orders
    GROUP BY Category, "Sub-Category"
),
ranked_subcategories AS (
    SELECT
        Category,
        "Sub-Category",
        "Total Sales",
        "Total Profit",
        "Profit Margin %",
        DENSE_RANK() OVER (
            PARTITION BY Category
            ORDER BY "Total Sales" DESC
        ) AS "Rank in Category"
    FROM subcategory_metrics
),
category_totals AS (
    SELECT
        Category,
        NULL AS "Sub-Category",
        SUM(Sales) AS "Total Sales",
        SUM(Profit) AS "Total Profit",
        1.0 * SUM(Profit) / NULLIF(SUM(Sales), 0) AS "Profit Margin %",
        NULL AS "Rank in Category",
        0 AS row_order
    FROM filtered_orders
    GROUP BY Category
),
detail_rows AS (
    SELECT
        Category,
        "Sub-Category",
        "Total Sales",
        "Total Profit",
        "Profit Margin %",
        "Rank in Category",
        1 AS row_order
    FROM ranked_subcategories
)
SELECT
    Category,
    "Sub-Category",
    "Total Sales",
    "Total Profit",
    "Profit Margin %",
    "Rank in Category"
FROM (
    SELECT * FROM category_totals
    UNION ALL
    SELECT * FROM detail_rows
)
ORDER BY Category, row_order, "Sub-Category";