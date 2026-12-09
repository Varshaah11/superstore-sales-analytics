-- Problem 4: Each Category's share of each month's 2026 Sales
WITH CategoryMonthlySales AS (
    -- Step 1: one row per category per month
    SELECT strftime('%Y-%m', [Order Date]) AS Sales_Month,
           [Category],
           SUM([Sales]) AS Category_Sales
    FROM Orders
    WHERE [Order Date] >= '2026-01-01' AND [Order Date] < '2027-01-01'
    GROUP BY strftime('%Y-%m', [Order Date]), [Category]
),
MonthlyTotals AS (
    -- Step 2: month total via window function, keeping one row per category-month
    SELECT Sales_Month, [Category], Category_Sales,
           SUM(Category_Sales) OVER (PARTITION BY Sales_Month) AS Monthly_Total
    FROM CategoryMonthlySales
)
SELECT Sales_Month, [Category],
       ROUND(Category_Sales, 2) AS Category_Sales,
       ROUND(Monthly_Total, 2) AS Monthly_Total,
       ROUND(Category_Sales * 100.0 / NULLIF(Monthly_Total, 0), 2) AS Sales_Mix_Percentage
FROM MonthlyTotals
ORDER BY Sales_Month, [Category];
