/*Running MTD customers*/
/*Part 1 - Creating a temporary table*/
IF OBJECT_ID(N'tempdb..#DailyCustomerSalesHistory', N'U') IS NOT NULL
    DROP TABLE #DailyCustomerSalesHistory;
GO

IF OBJECT_ID(N'[Contoso].[dbo].[Daily_MTD_Running_Customer_Analysis_2023_2025]', N'U') IS NOT NULL
    DROP TABLE [Contoso].[dbo].[Daily_MTD_Running_Customer_Analysis_2023_2025];
GO

USE [Contoso]
GO

DECLARE @StartYM INT = 202301;
DECLARE @EndYM   INT = 202512;


-- 1. Single pass over [dbo].[Sales] + [dbo].[Date] up through @EndYM
--    Includes pre-2023 history so lifetime first purchase and prior-month activity are exact
SELECT
    s.[Customer Key] 
	, d.[Year Month Number] 
	, DATEFROMPARTS ( d.[Year], d.[Month Number], 1 ) AS [Month Start Date] 
	, d.[Date] 
	, d.[Date Key] 
	, d.[Year Month] 
	, d.[Year Month Short] 
	, COUNT ( DISTINCT s.[Order Key] ) AS [Daily Orders] 
	, SUM ( CAST ( s.[Net Revenue in USD] AS FLOAT ) ) AS [Daily Net Revenue] 
	, SUM ( CAST ( s.[Gross Profit] AS FLOAT ) ) AS [Daily Gross Profit] 
INTO #DailyCustomerSalesHistory 
FROM [dbo].[Sales] AS s 
INNER JOIN [dbo].[Date] AS d 
    ON d.[Date Key] = s.[Order Date Key] 
WHERE d.[Year Month Number] <= @EndYM 
GROUP BY 
    s.[Customer Key] 
	, d.[Year Month Number] 
	, DATEFROMPARTS ( d.[Year], d.[Month Number], 1 ) 
	, d.[Date] 
	, d.[Date Key] 
	, d.[Year Month] 
	, d.[Year Month Short] 
HAVING SUM(CAST(s.[Net Revenue in USD] AS FLOAT)) > 0 
    OR COUNT(DISTINCT s.[Order Key]) > 0; 
GO 

CREATE CLUSTERED COLUMNSTORE INDEX [CCI_DailyCustomerSalesHistory] 
ON #DailyCustomerSalesHistory; 
GO 

