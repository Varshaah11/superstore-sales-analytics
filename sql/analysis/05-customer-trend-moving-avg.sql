-- Problem 5: Customer monthly trend, previous month, 3-month moving average,
-- for customers active in 6+ months of 2026, ranked by 2026 Sales within Segment
WITH RECURSIVE Months AS (
    -- Step 1: calendar of all 12 months of 2026
    SELECT '2026-01' AS Sales_Month
    UNION ALL
    SELECT strftime('%Y-%m', date(Sales_Month || '-01', '+1 month'))
    FROM Months
    WHERE Sales_Month < '2026-12'
),
MonthlySales AS (
    -- Step 2: monthly sales per customer (only months with orders)
    SELECT [Customer ID], [Segment],
           strftime('%Y-%m', [Order Date]) AS Sales_Month,
           SUM([Sales]) AS Monthly_Sales
    FROM Orders
    WHERE [Order Date] >= '2026-01-01' AND [Order Date] < '2027-01-01'
    GROUP BY [Customer ID], [Segment], strftime('%Y-%m', [Order Date])
),
EligibleCustomers AS (
    -- Step 3: customers with sales in at least 6 different months
    SELECT [Customer ID], [Segment], COUNT(*) AS Active_Months
    FROM MonthlySales
    GROUP BY [Customer ID], [Segment]
    HAVING COUNT(*) >= 6
),
CustomerRanking AS (
    -- Step 4: rank eligible customers by 2026 total within their Segment
    SELECT m.[Customer ID], m.[Segment], SUM(m.Monthly_Sales) AS Total_Sales,
           RANK() OVER (PARTITION BY m.[Segment] ORDER BY SUM(m.Monthly_Sales) DESC) AS Customer_Rank
    FROM MonthlySales m
    JOIN EligibleCustomers e ON m.[Customer ID] = e.[Customer ID]
    GROUP BY m.[Customer ID], m.[Segment]
),
CustomerMonthlyGrid AS (
    -- Step 5: one row per eligible customer per month; months with no orders = 0
    -- (so LAG means "previous calendar month", not "previous purchase")
    SELECT e.[Customer ID], e.[Segment], mo.Sales_Month,
           COALESCE(s.Monthly_Sales, 0) AS Monthly_Sales
    FROM EligibleCustomers e
    CROSS JOIN Months mo
    LEFT JOIN MonthlySales s
           ON s.[Customer ID] = e.[Customer ID] AND s.Sales_Month = mo.Sales_Month
),
CustomerTrends AS (
    -- Step 6: previous month and 3-month moving average per customer
    SELECT [Customer ID], [Segment], Sales_Month, Monthly_Sales,
           LAG(Monthly_Sales) OVER (PARTITION BY [Customer ID] ORDER BY Sales_Month) AS Previous_Month_Sales,
           AVG(Monthly_Sales) OVER (PARTITION BY [Customer ID] ORDER BY Sales_Month
                                    ROWS BETWEEN 2 PRECEDING AND CURRENT ROW) AS Three_Month_Average
    FROM CustomerMonthlyGrid
)
SELECT t.[Segment], t.[Customer ID], t.Sales_Month,
       ROUND(t.Monthly_Sales, 2) AS Monthly_Sales,
       ROUND(t.Previous_Month_Sales, 2) AS Previous_Month_Sales,
       ROUND(t.Three_Month_Average, 2) AS Three_Month_Average,
       ROUND(r.Total_Sales, 2) AS Total_Sales,
       r.Customer_Rank
FROM CustomerTrends t
JOIN CustomerRanking r ON t.[Customer ID] = r.[Customer ID] AND t.[Segment] = r.[Segment]
ORDER BY t.[Segment], r.Customer_Rank, t.[Customer ID], t.Sales_Month;
