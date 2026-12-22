USE AdventureWorks2025;
GO

-- 1. Criar o schema para a análise de dados

IF SCHEMA_ID('analytics') IS NULL
    EXEC('CREATE SCHEMA analytics');
GO


-- 2. Criar a vista analítica de rentabilidade

CREATE OR ALTER VIEW analytics.vw_SalesProfitability
AS

SELECT
    -- Informações da encomenda
    soh.SalesOrderID,
    sod.SalesOrderDetailID,
    soh.OrderDate,
    YEAR(soh.OrderDate) AS SalesYear,
    MONTH(soh.OrderDate) AS SalesMonth,
    soh.CustomerID,
    soh.TerritoryID,

    -- Informações do produto
    p.ProductID,
    p.Name AS ProductName,
    ps.Name AS ProductSubcategory,
    pc.Name AS ProductCategory,

    -- Informações do território
    st.Name AS TerritoryName,
    st.CountryRegionCode,
    st.[Group] AS TerritoryGroup,

    -- Informações de vendas
    sod.OrderQty,
    sod.UnitPrice,
    sod.UnitPriceDiscount,
    sod.LineTotal AS SalesRevenue,

    -- Custo histórico
    cost.UnitCost,
    cost.CostMatchCount,

    -- Custo total estimado
    CASE
        WHEN cost.CostMatchCount = 1
        THEN sod.OrderQty * cost.UnitCost
        ELSE NULL
    END AS EstimatedCost,

    -- Lucro bruto estimado
    CASE
        WHEN cost.CostMatchCount = 1
        THEN sod.LineTotal
             - sod.OrderQty * cost.UnitCost
        ELSE NULL
    END AS EstimatedGrossProfit,

    -- Estado da correspondência do custo
    CASE
        WHEN cost.CostMatchCount = 0
            THEN 'Missing Cost'
        WHEN cost.CostMatchCount = 1
             AND cost.UnitCost IS NOT NULL
            THEN 'Valid Cost'
        ELSE 'Review Cost'
    END AS CostStatus

FROM Sales.SalesOrderDetail AS sod

INNER JOIN Sales.SalesOrderHeader AS soh
    ON sod.SalesOrderID = soh.SalesOrderID

INNER JOIN Production.Product AS p
    ON sod.ProductID = p.ProductID

LEFT JOIN Production.ProductSubcategory AS ps
    ON p.ProductSubcategoryID =
       ps.ProductSubcategoryID

LEFT JOIN Production.ProductCategory AS pc
    ON ps.ProductCategoryID =
       pc.ProductCategoryID

LEFT JOIN Sales.SalesTerritory AS st
    ON soh.TerritoryID = st.TerritoryID

OUTER APPLY (
    SELECT
        COUNT(*) AS CostMatchCount,
        MAX(pch.StandardCost) AS UnitCost
    FROM Production.ProductCostHistory AS pch
    WHERE pch.ProductID = sod.ProductID
      AND soh.OrderDate >= pch.StartDate
      AND (
          soh.OrderDate <= pch.EndDate
          OR pch.EndDate IS NULL
      )
) AS cost

WHERE soh.Status = 5;
GO


SELECT TOP (20)
    SalesOrderID,
    OrderDate,
    ProductName,
    ProductCategory,
    SalesRevenue,
    UnitCost,
    EstimatedCost,
    EstimatedGrossProfit,
    CostStatus
FROM analytics.vw_SalesProfitability
ORDER BY OrderDate, SalesOrderID;



SELECT
    COUNT(*) AS TotalSalesLines,

    SUM(CASE
        WHEN CostStatus = 'Valid Cost' THEN 1
        ELSE 0
    END) AS ValidCostLines,

    SUM(CASE
        WHEN CostStatus = 'Missing Cost' THEN 1
        ELSE 0
    END) AS MissingCostLines,

    SUM(CASE
        WHEN CostStatus = 'Review Cost' THEN 1
        ELSE 0
    END) AS ReviewCostLines,

    ROUND(
        100.0 * SUM(CASE
            WHEN CostStatus = 'Valid Cost' THEN 1
            ELSE 0
        END) / NULLIF(COUNT(*), 0),
        2
    ) AS CostCoveragePct

FROM analytics.vw_SalesProfitability;



SELECT
    ROUND(
        SUM(SalesRevenue), 2
    ) AS TotalSalesRevenue,

    ROUND(
        SUM(CASE
            WHEN CostStatus = 'Valid Cost'
            THEN SalesRevenue
            ELSE 0
        END), 2
    ) AS RevenueWithValidCost,

    ROUND(
        100.0 *
        SUM(CASE
            WHEN CostStatus = 'Valid Cost'
            THEN SalesRevenue
            ELSE 0
        END)
        / NULLIF(SUM(SalesRevenue), 0),
        2
    ) AS RevenueCoveragePct

FROM analytics.vw_SalesProfitability;


SELECT
    (
        SELECT COUNT(*)
        FROM Sales.SalesOrderDetail AS sod
        INNER JOIN Sales.SalesOrderHeader AS soh
            ON sod.SalesOrderID = soh.SalesOrderID
        WHERE soh.Status = 5
    ) AS OriginalSalesLines,

    (
        SELECT COUNT(*)
        FROM analytics.vw_SalesProfitability
    ) AS ViewSalesLines;


    
SELECT
    COALESCE(
        ProductCategory,
        'Unclassified'
    ) AS ProductCategory,

    ROUND(
        SUM(SalesRevenue), 2
    ) AS TotalSalesRevenue,

    ROUND(
        SUM(CASE
            WHEN CostStatus = 'Valid Cost'
            THEN SalesRevenue
            ELSE 0
        END), 2
    ) AS AnalyzedRevenue,

    ROUND(
        SUM(EstimatedCost), 2
    ) AS EstimatedCost,

    ROUND(
        SUM(EstimatedGrossProfit), 2
    ) AS EstimatedGrossProfit,

    ROUND(
        100.0 * SUM(EstimatedGrossProfit)
        / NULLIF(
            SUM(CASE
                WHEN CostStatus = 'Valid Cost'
                THEN SalesRevenue
                ELSE 0
            END), 0
        ), 2
    ) AS EstimatedGrossMarginPct

FROM analytics.vw_SalesProfitability

GROUP BY
    COALESCE(ProductCategory, 'Unclassified')

ORDER BY EstimatedGrossProfit DESC;



SELECT
    COALESCE(
        TerritoryName,
        'Unassigned'
    ) AS TerritoryName,

    TerritoryGroup,

    ROUND(
        SUM(SalesRevenue), 2
    ) AS TotalSalesRevenue,

    ROUND(
        SUM(CASE
            WHEN CostStatus = 'Valid Cost'
            THEN SalesRevenue
            ELSE 0
        END), 2
    ) AS AnalyzedRevenue,

    ROUND(
        SUM(EstimatedCost), 2
    ) AS EstimatedCost,

    ROUND(
        SUM(EstimatedGrossProfit), 2
    ) AS EstimatedGrossProfit,

    ROUND(
        100.0 * SUM(EstimatedGrossProfit)
        / NULLIF(
            SUM(CASE
                WHEN CostStatus = 'Valid Cost'
                THEN SalesRevenue
                ELSE 0
            END), 0
        ), 2
    ) AS EstimatedGrossMarginPct

FROM analytics.vw_SalesProfitability

GROUP BY
    TerritoryName,
    TerritoryGroup

ORDER BY EstimatedGrossProfit DESC;



WITH RevenueCheck AS (
    SELECT
        (
            SELECT SUM(SubTotal)
            FROM Sales.SalesOrderHeader
            WHERE Status = 5
        ) AS OriginalRevenue,

        (
            SELECT SUM(SalesRevenue)
            FROM analytics.vw_SalesProfitability
        ) AS ViewRevenue
)

SELECT
    ROUND(OriginalRevenue, 2)
        AS OriginalRevenue,

    ROUND(ViewRevenue, 2)
        AS ViewRevenue,

    ROUND(
        OriginalRevenue - ViewRevenue, 2
    ) AS RevenueDifference

FROM RevenueCheck;

SELECT
    COUNT(*) AS TotalSalesLines,

    SUM(
        CASE
            WHEN TerritoryID IS NULL THEN 1
            ELSE 0
        END
    ) AS SalesWithoutTerritory

FROM analytics.vw_SalesProfitability;