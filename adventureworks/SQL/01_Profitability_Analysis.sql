USE AdventureWorks2025;
GO


SELECT TOP (20)
    ProductID,
    StartDate,
    EndDate,
    StandardCost
FROM Production.ProductCostHistory
ORDER BY ProductID, StartDate;



SELECT TOP (20)
    p.ProductID,
    p.Name AS ProductName,
    p.StandardCost AS CurrentStandardCost,
    pch.StartDate,
    pch.EndDate,
    pch.StandardCost AS HistoricalStandardCost
FROM Production.Product AS p
INNER JOIN Production.ProductCostHistory AS pch
    ON p.ProductID = pch.ProductID
ORDER BY p.ProductID, pch.StartDate;



SELECT TOP (20)
    soh.SalesOrderID,
    soh.OrderDate,
    sod.ProductID,
    sod.OrderQty,
    sod.LineTotal,
    pch.StandardCost AS UnitCost

FROM Sales.SalesOrderDetail AS sod

INNER JOIN Sales.SalesOrderHeader AS soh
    ON sod.SalesOrderID = soh.SalesOrderID

LEFT JOIN Production.ProductCostHistory AS pch
    ON sod.ProductID = pch.ProductID
    AND soh.OrderDate >= pch.StartDate
    AND (
        soh.OrderDate <= pch.EndDate
        OR pch.EndDate IS NULL
    )

WHERE soh.Status = 5

ORDER BY
    soh.OrderDate,
    soh.SalesOrderID,
    sod.SalesOrderDetailID;

    
WITH CostMatches AS (
    SELECT
        sod.SalesOrderID,
        sod.SalesOrderDetailID,
        COUNT(pch.ProductID) AS MatchingCosts

    FROM Sales.SalesOrderDetail AS sod

    INNER JOIN Sales.SalesOrderHeader AS soh
        ON sod.SalesOrderID = soh.SalesOrderID

    LEFT JOIN Production.ProductCostHistory AS pch
        ON sod.ProductID = pch.ProductID
        AND soh.OrderDate >= pch.StartDate
        AND (
            soh.OrderDate <= pch.EndDate
            OR pch.EndDate IS NULL
        )

    WHERE soh.Status = 5

    GROUP BY
        sod.SalesOrderID,
        sod.SalesOrderDetailID
)

SELECT
    COUNT(*) AS TotalSalesLines,

    SUM(CASE
        WHEN MatchingCosts = 1 THEN 1
        ELSE 0
    END) AS LinesWithOneCost,

    SUM(CASE
        WHEN MatchingCosts = 0 THEN 1
        ELSE 0
    END) AS LinesWithoutCost,

    SUM(CASE
        WHEN MatchingCosts > 1 THEN 1
        ELSE 0
    END) AS LinesWithMultipleCosts

FROM CostMatches;



WITH SalesCosts AS (
    SELECT
        sod.SalesOrderID,
        sod.SalesOrderDetailID,
        sod.ProductID,
        sod.OrderQty,
        sod.LineTotal,

        COUNT(pch.ProductID) AS MatchingCosts,
        MAX(pch.StandardCost) AS UnitCost

    FROM Sales.SalesOrderDetail AS sod

    INNER JOIN Sales.SalesOrderHeader AS soh
        ON sod.SalesOrderID = soh.SalesOrderID

    LEFT JOIN Production.ProductCostHistory AS pch
        ON sod.ProductID = pch.ProductID
        AND soh.OrderDate >= pch.StartDate
        AND (
            soh.OrderDate <= pch.EndDate
            OR pch.EndDate IS NULL
        )

    WHERE soh.Status = 5

    GROUP BY
        sod.SalesOrderID,
        sod.SalesOrderDetailID,
        sod.ProductID,
        sod.OrderQty,
        sod.LineTotal
)

SELECT
    COUNT(*) AS AnalyzedSalesLines,

    ROUND(
        SUM(LineTotal), 2
    ) AS SalesRevenue,

    ROUND(
        SUM(OrderQty * UnitCost), 2
    ) AS EstimatedCost,

    ROUND(
        SUM(LineTotal - OrderQty * UnitCost), 2
    ) AS EstimatedGrossProfit,

    ROUND(
        100.0 *
        SUM(LineTotal - OrderQty * UnitCost)
        / NULLIF(SUM(LineTotal), 0),
        2
    ) AS EstimatedGrossMarginPct

FROM SalesCosts
WHERE MatchingCosts = 1;


WITH ProductProfit AS (
    SELECT
        sod.SalesOrderID,
        sod.SalesOrderDetailID,
        p.ProductID,
        p.Name AS ProductName,
        sod.OrderQty,
        sod.LineTotal,

        COUNT(pch.ProductID) AS MatchingCosts,
        MAX(pch.StandardCost) AS UnitCost

    FROM Sales.SalesOrderDetail AS sod

    INNER JOIN Sales.SalesOrderHeader AS soh
        ON sod.SalesOrderID = soh.SalesOrderID

    INNER JOIN Production.Product AS p
        ON sod.ProductID = p.ProductID

    LEFT JOIN Production.ProductCostHistory AS pch
        ON sod.ProductID = pch.ProductID
        AND soh.OrderDate >= pch.StartDate
        AND (
            soh.OrderDate <= pch.EndDate
            OR pch.EndDate IS NULL
        )

    WHERE soh.Status = 5

    GROUP BY
        sod.SalesOrderID,
        sod.SalesOrderDetailID,
        p.ProductID,
        p.Name,
        sod.OrderQty,
        sod.LineTotal
)

SELECT TOP (10)
    ProductID,
    ProductName,

    SUM(OrderQty) AS UnitsSold,

    ROUND(
        SUM(LineTotal), 2
    ) AS SalesRevenue,

    ROUND(
        SUM(OrderQty * UnitCost), 2
    ) AS EstimatedCost,

    ROUND(
        SUM(LineTotal - OrderQty * UnitCost), 2
    ) AS EstimatedGrossProfit,

    ROUND(
        100.0 *
        SUM(LineTotal - OrderQty * UnitCost)
        / NULLIF(SUM(LineTotal), 0),
        2
    ) AS EstimatedGrossMarginPct

FROM ProductProfit
WHERE MatchingCosts = 1

GROUP BY
    ProductID,
    ProductName

ORDER BY EstimatedGrossProfit DESC;
