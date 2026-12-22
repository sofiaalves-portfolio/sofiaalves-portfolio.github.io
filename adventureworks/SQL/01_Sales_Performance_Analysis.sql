USE AdventureWorks2025;
GO

SELECT DB_NAME() AS CurrentDatabase;


SELECT
    Status,
    COUNT(*) AS TotalOrders
FROM Sales.SalesOrderHeader
GROUP BY Status
ORDER BY Status;


SELECT
    ROUND(SUM(sod.LineTotal), 2)
        AS TotalSalesRevenue
FROM Sales.SalesOrderDetail AS sod
INNER JOIN Sales.SalesOrderHeader AS soh
    ON sod.SalesOrderID = soh.SalesOrderID
WHERE soh.Status = 5;


SELECT
    COUNT(*) AS TotalOrders,

    ROUND(
        SUM(SubTotal), 2
    ) AS TotalSalesRevenue,

    ROUND(
        AVG(SubTotal), 2
    ) AS AverageOrderValue

FROM Sales.SalesOrderHeader
WHERE Status = 5;



SELECT
    YEAR(OrderDate) AS SalesYear,
    MONTH(OrderDate) AS SalesMonth,

    COUNT(*) AS TotalOrders,

    ROUND(
        SUM(SubTotal), 2
    ) AS SalesRevenue

FROM Sales.SalesOrderHeader
WHERE Status = 5

GROUP BY
    YEAR(OrderDate),
    MONTH(OrderDate)

ORDER BY
    SalesYear,
    SalesMonth;

    
SELECT TOP (10)
    p.ProductID,
    p.Name AS ProductName,

    SUM(sod.OrderQty) AS UnitsSold,

    ROUND(
        SUM(sod.LineTotal), 2
    ) AS SalesRevenue

FROM Sales.SalesOrderDetail AS sod

INNER JOIN Sales.SalesOrderHeader AS soh
    ON sod.SalesOrderID = soh.SalesOrderID

INNER JOIN Production.Product AS p
    ON sod.ProductID = p.ProductID

WHERE soh.Status = 5

GROUP BY
    p.ProductID,
    p.Name

ORDER BY UnitsSold DESC;


SELECT
    pc.Name AS ProductCategory,

    SUM(sod.OrderQty) AS UnitsSold,

    ROUND(
        SUM(sod.LineTotal), 2
    ) AS SalesRevenue

FROM Sales.SalesOrderDetail AS sod

INNER JOIN Sales.SalesOrderHeader AS soh
    ON sod.SalesOrderID = soh.SalesOrderID

INNER JOIN Production.Product AS p
    ON sod.ProductID = p.ProductID

INNER JOIN Production.ProductSubcategory AS ps
    ON p.ProductSubcategoryID =
       ps.ProductSubcategoryID

INNER JOIN Production.ProductCategory AS pc
    ON ps.ProductCategoryID =
       pc.ProductCategoryID

WHERE soh.Status = 5

GROUP BY pc.Name

ORDER BY SalesRevenue DESC;



SELECT
    st.[Group] AS TerritoryGroup,
    st.CountryRegionCode,
    st.Name AS TerritoryName,

    COUNT(*) AS TotalOrders,

    ROUND(
        SUM(soh.SubTotal), 2
    ) AS SalesRevenue

FROM Sales.SalesOrderHeader AS soh

INNER JOIN Sales.SalesTerritory AS st
    ON soh.TerritoryID = st.TerritoryID

WHERE soh.Status = 5

GROUP BY
    st.[Group],
    st.CountryRegionCode,
    st.Name

ORDER BY SalesRevenue DESC;



SELECT
    (
        SELECT SUM(SubTotal)
        FROM Sales.SalesOrderHeader
        WHERE Status = 5
    ) AS HeaderRevenue,

    (
        SELECT SUM(sod.LineTotal)
        FROM Sales.SalesOrderDetail AS sod

        INNER JOIN Sales.SalesOrderHeader AS soh
            ON sod.SalesOrderID = soh.SalesOrderID

        WHERE soh.Status = 5
    ) AS DetailRevenue;

