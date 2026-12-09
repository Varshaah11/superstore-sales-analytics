-- Problem 1: Top 3 customers by total Sales in each Region
WITH CustomerSales AS (
    -- Step 1: one row per customer per region
    SELECT [Region], [Customer ID], SUM([Sales]) AS Total_Sales
    FROM Orders
    GROUP BY [Region], [Customer ID]
),
RankedCustomers AS (
    -- Step 2: rank customers within each region (Customer ID breaks ties)
    SELECT [Region], [Customer ID], Total_Sales,
           ROW_NUMBER() OVER (
               PARTITION BY [Region]
               ORDER BY Total_Sales DESC, [Customer ID] ASC
           ) AS Customer_Rank
    FROM CustomerSales
)
SELECT [Region], [Customer ID], ROUND(Total_Sales, 2) AS Total_Sales, Customer_Rank
FROM RankedCustomers
WHERE Customer_Rank <= 3
ORDER BY [Region], Customer_Rank;
