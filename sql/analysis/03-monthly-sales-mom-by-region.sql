-- Problem 3: Monthly 2026 Sales by Region with previous month and MoM % change
WITH MonthlySales AS (
    -- Step 1: one row per region per month (date range filter keeps [Order Date] index-friendly)
    SELECT [Region],
           strftime('%Y-%m', [Order Date]) AS Sales_Month,
           SUM([Sales]) AS Total_Sales
    FROM Orders
    WHERE [Order Date] >= '2026-01-01' AND [Order Date] < '2027-01-01'
    GROUP BY [Region], strftime('%Y-%m', [Order Date])
),
PreviousSales AS (
    -- Step 2: previous month's sales within the same region
    SELECT [Region], Sales_Month, Total_Sales,
           LAG(Total_Sales) OVER (PARTITION BY [Region] ORDER BY Sales_Month) AS Previous_Month_Sales
    FROM MonthlySales
)
SELECT [Region], Sales_Month,
       ROUND(Total_Sales, 2) AS Total_Sales,
       ROUND(Previous_Month_Sales, 2) AS Previous_Month_Sales,
       ROUND((Total_Sales - Previous_Month_Sales) * 100.0
             / NULLIF(Previous_Month_Sales, 0), 2) AS MoM_Percentage   -- NULLIF avoids divide-by-zero
FROM PreviousSales
ORDER BY [Region], Sales_Month;
