--List the first 10 orders with customer account numbers.

SELECT TOP 10 h.SalesOrderID, h.OrderDate, c.AccountNumber, h.TotalDue
FROM Sales.SalesOrderHeader h
JOIN Sales.Customer c
  ON h.CustomerID = c.CustomerID;

 -- Find the total revenue per customer.

  SELECT c.CustomerID, c.AccountNumber, SUM(h.TotalDue) AS TotalSpent
FROM Sales.Customer c
JOIN Sales.SalesOrderHeader h
  ON c.CustomerID = h.CustomerID
GROUP BY c.CustomerID, c.AccountNumber
ORDER BY TotalSpent DESC;

--Find the number of orders per territory.
SELECT h.TerritoryID, COUNT(h.SalesOrderID) AS OrdersCount
FROM Sales.SalesOrderHeader h
JOIN Sales.Customer c
  ON h.CustomerID = c.CustomerID
GROUP BY h.TerritoryID;

--Get the top 5 customers with the highest average order value.
SELECT TOP 5 c.CustomerID, c.AccountNumber, AVG(h.TotalDue) AS AvgOrderValue
FROM Sales.Customer c
JOIN Sales.SalesOrderHeader h
  ON c.CustomerID = h.CustomerID
GROUP BY c.CustomerID, c.AccountNumber
ORDER BY AvgOrderValue DESC;


--Find customers who placed more than 10 orders.

SELECT c.CustomerID, c.AccountNumber, COUNT(h.SalesOrderID) AS OrdersPlaced
FROM Sales.Customer c
JOIN Sales.SalesOrderHeader h
  ON c.CustomerID = h.CustomerID
GROUP BY c.CustomerID, c.AccountNumber
HAVING COUNT(h.SalesOrderID) > 10;




-- Show yearly revenue per territory.

SELECT YEAR(h.OrderDate) AS Year, h.TerritoryID, SUM(h.TotalDue) AS Revenue
FROM Sales.SalesOrderHeader h
JOIN Sales.Customer c
  ON h.CustomerID = c.CustomerID
GROUP BY YEAR(h.OrderDate), h.TerritoryID
ORDER BY Year, Revenue DESC;

-- Find the first order date for each customer.

SELECT c.CustomerID, MIN(h.OrderDate) AS FirstOrderDate
FROM Sales.Customer c
JOIN Sales.SalesOrderHeader h
  ON c.CustomerID = h.CustomerID
GROUP BY c.CustomerID;


--  Find the last order date for each customer.

SELECT c.CustomerID, MAX(h.OrderDate) AS LastOrderDate
FROM Sales.Customer c
JOIN Sales.SalesOrderHeader h
  ON c.CustomerID = h.CustomerID
GROUP BY c.CustomerID;


-- Get the top 5 customers with the largest single order.

SELECT TOP 5 c.CustomerID, c.AccountNumber, MAX(h.TotalDue) AS LargestOrder
FROM Sales.Customer c
JOIN Sales.SalesOrderHeader h
  ON c.CustomerID = h.CustomerID
GROUP BY c.CustomerID, c.AccountNumber
ORDER BY LargestOrder DESC;


---  Find the average shipping delay per customer.

SELECT c.CustomerID, AVG(DATEDIFF(DAY, h.OrderDate, h.ShipDate)) AS AvgShipDelay
FROM Sales.Customer c
JOIN Sales.SalesOrderHeader h
  ON c.CustomerID = h.CustomerID
WHERE h.ShipDate IS NOT NULL
GROUP BY c.CustomerID;


-- List online vs offline orders by customer.

SELECT c.CustomerID,
       SUM(CASE WHEN h.OnlineOrderFlag = 1 THEN 1 ELSE 0 END) AS OnlineOrders,
       SUM(CASE WHEN h.OnlineOrderFlag = 0 THEN 1 ELSE 0 END) AS OfflineOrders
FROM Sales.Customer c
JOIN Sales.SalesOrderHeader h
  ON c.CustomerID = h.CustomerID
GROUP BY c.CustomerID;



--  Find customers who spent more than $100,000 in total.

SELECT c.CustomerID, c.AccountNumber, SUM(h.TotalDue) AS TotalSpent
FROM Sales.Customer c
JOIN Sales.SalesOrderHeader h
  ON c.CustomerID = h.CustomerID
GROUP BY c.CustomerID, c.AccountNumber
HAVING SUM(h.TotalDue) > 100000
ORDER BY TotalSpent DESC;


-- Find monthly revenue trends per year.

SELECT YEAR(h.OrderDate) AS OrderYear, MONTH(h.OrderDate) AS OrderMonth,
       SUM(h.TotalDue) AS MonthlyRevenue
FROM Sales.Customer c
JOIN Sales.SalesOrderHeader h
  ON c.CustomerID = h.CustomerID
GROUP BY YEAR(h.OrderDate), MONTH(h.OrderDate)
ORDER BY OrderYear, OrderMonth;


-- Get the top 3 territories with the highest revenue each year.

WITH TerritoryRevenue AS (
    SELECT YEAR(h.OrderDate) AS Year, h.TerritoryID,
           SUM(h.TotalDue) AS Revenue
    FROM Sales.Customer c
    JOIN Sales.SalesOrderHeader h
      ON c.CustomerID = h.CustomerID
    GROUP BY YEAR(h.OrderDate), h.TerritoryID),Ranked AS (
    SELECT Year, TerritoryID, Revenue,
           RANK() OVER (PARTITION BY Year ORDER BY Revenue DESC) AS RankNo
    FROM TerritoryRevenue)
SELECT Year, TerritoryID, Revenue
FROM Ranked
WHERE RankNo <= 3;


--- Find churned customers: customers who placed orders in one year but not in the following year.


WITH CustomerYear AS (
    SELECT c.CustomerID, YEAR(h.OrderDate) AS OrderYear
    FROM Sales.Customer c
    JOIN Sales.SalesOrderHeader h
      ON c.CustomerID = h.CustomerID
    GROUP BY c.CustomerID, YEAR(h.OrderDate)),Churned AS (
    SELECT DISTINCT cy1.CustomerID, cy1.OrderYear
    FROM CustomerYear cy1
    LEFT JOIN CustomerYear cy2
      ON cy1.CustomerID = cy2.CustomerID
     AND cy2.OrderYear = cy1.OrderYear + 1
    WHERE cy2.CustomerID IS NULL)
SELECT * FROM Churned
ORDER BY OrderYear;
