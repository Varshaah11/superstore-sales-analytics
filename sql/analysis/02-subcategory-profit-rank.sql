-- Problem 2: Rank Sub-Categories by total Profit within each Category
-- Note: no two sub-categories have identical profit, so RANK and DENSE_RANK match here.
-- With a tie at rank 3, RANK would give 3,3,5 and DENSE_RANK 3,3,4.
WITH SubCategoryProfit AS (
    SELECT [Category], [Sub-Category], SUM([Profit]) AS Total_Profit
    FROM Orders
    GROUP BY [Category], [Sub-Category]
)
SELECT [Category], [Sub-Category], ROUND(Total_Profit, 2) AS Total_Profit,
       RANK()       OVER (PARTITION BY [Category] ORDER BY Total_Profit DESC) AS Profit_Rank,
       DENSE_RANK() OVER (PARTITION BY [Category] ORDER BY Total_Profit DESC) AS Dense_Profit_Rank
FROM SubCategoryProfit
ORDER BY [Category], Profit_Rank;
