:ON ERROR EXIT
-- Run once against a new, empty SQL Server 2017+ database, in SQLCMD mode.
-- Provide DataDir as the server-readable directory containing the CSVs. See README.
IF DB_ID() <= 4 OR EXISTS (SELECT 1 FROM sys.tables WHERE is_ms_shipped = 0)
    THROW 51000, 'Choose an empty practice database before loading these tables.', 1;
GO
SET NOCOUNT ON;
SET LANGUAGE us_english;
SET DATEFORMAT ymd;
GO

CREATE TABLE WalmartSales(
InvoiceID VARCHAR(20),
Branch CHAR(1),
City VARCHAR(50),
CustomerType VARCHAR(20),
Gender VARCHAR(10),
ProductLine VARCHAR(100),
UnitPrice DECIMAL(15,6),
Quantity INT,
Tax DECIMAL(15,6),
Total DECIMAL(15,6),
Date DATE,
Time TIME,
Payment VARCHAR(20),
COGS DECIMAL(15,6),
GrossMarginPercentage DECIMAL(15,9),
GrossIncome DECIMAL(15,6),
Rating DECIMAL(15,6)
)

BULK INSERT WalmartSales
FROM '$(DataDir)\WalmartSalesData.csv'
WITH (
    FORMAT = 'CSV', FIRSTROW = 2, CHECK_CONSTRAINTS,
    FIELDTERMINATOR = ',', ROWTERMINATOR = '0x0a', MAXERRORS = 0
);
GO

SELECT * FROM WalmartSales

-- Add new column timeofday (Morning, Afternoon, Evening)
ALTER TABLE WalmartSales ADD TimeOfDay VARCHAR(20)

-- Add new column dayname (Mon, Tue, etc.)
ALTER TABLE WalmartSales ADD DayName VARCHAR(10)

-- Add new column monthname (Jan, Feb, etc.)
ALTER TABLE WalmartSales ADD MonthName VARCHAR(10)

GO

-- Update timeofday column based on time
UPDATE WalmartSales
SET TimeOfDay =
CASE
WHEN CAST(Time AS TIME) BETWEEN '00:00:00' AND '11:59:59' THEN 'Morning'
WHEN CAST(Time AS TIME) BETWEEN '12:00:00' AND '17:59:59' THEN 'Afternoon'
ELSE 'Evening'
END

-- Update dayname column based on date
UPDATE WalmartSales
SET DayName = DATENAME(WEEKDAY, Date)

-- Update monthname column based on date
UPDATE WalmartSales
SET MonthName = FORMAT(Date, 'MMM')

SELECT * FROM WalmartSales

-- QUERIES

-- 1. How many unique cities does the data have?
SELECT COUNT(DISTINCT City) AS Cities FROM WalmartSales

-- 2. In which city is each branch located?
SELECT DISTINCT branch, city FROM WalmartSales

-- 3. How many unique product lines does the data have?
SELECT COUNT(DISTINCT ProductLine) AS unique_product_lines FROM WalmartSales

-- 4. What is the most common payment method?
SELECT TOP 1 Payment, COUNT(*) AS Frequency
FROM WalmartSales
GROUP BY Payment
ORDER BY Frequency DESC

-- 5. What is the most selling product line?
SELECT TOP 1 ProductLine, SUM(quantity) AS Total_Quantity
FROM WalmartSales
GROUP BY ProductLine
ORDER BY total_quantity DESC

-- 6. What is the total revenue by month?
SELECT MonthName, SUM(total) AS total_revenue
FROM WalmartSales
GROUP BY MonthName
ORDER BY total_revenue DESC

-- 7. Which month had the largest COGS?
SELECT TOP 1 monthname, SUM(cogs) AS total_cogs
FROM WalmartSales
GROUP BY monthname
ORDER BY total_cogs DESC

-- 8. What product line had the largest revenue?
SELECT TOP 1 productline, SUM(total) AS total_revenue
FROM WalmartSales
GROUP BY productline
ORDER BY total_revenue DESC

-- 9. Which city had the largest revenue?
SELECT TOP 1 city, SUM(total) AS total_revenue
FROM WalmartSales
GROUP BY city
ORDER BY total_revenue DESC

-- 10. What product line had the largest average VAT percentage?
SELECT TOP 1 WITH TIES productline, AVG(100 * Tax / NULLIF(UnitPrice * Quantity, 0)) AS avg_tax_percent
FROM WalmartSales
GROUP BY productline
ORDER BY avg_tax_percent DESC

-- 11. Classify each product line as "Good" or "Bad" based on average quantity
SELECT productline, AVG(CAST(Quantity AS decimal(12,2))) AS avg_quantity,
CASE
WHEN AVG(CAST(Quantity AS decimal(12,2))) > (SELECT AVG(CAST(Quantity AS decimal(12,2))) FROM WalmartSales) THEN 'Good'
ELSE 'Bad'
END AS performance
FROM WalmartSales
GROUP BY productline

-- 12. Which branch sold more products than average?
SELECT branch, SUM(quantity) AS total_quantity
FROM WalmartSales
GROUP BY branch
HAVING SUM(quantity) > (
    SELECT AVG(CAST(BranchQty AS decimal(12,2))) FROM (
        SELECT SUM(Quantity) AS BranchQty FROM WalmartSales GROUP BY Branch
    ) b
)

-- 13. What is the most common product line by gender?
;WITH GenderLines AS (
    SELECT Gender, ProductLine, COUNT(*) AS Invoices,
           DENSE_RANK() OVER (PARTITION BY Gender ORDER BY COUNT(*) DESC) AS LineRank
    FROM WalmartSales GROUP BY Gender, ProductLine
)
SELECT Gender, ProductLine, Invoices FROM GenderLines WHERE LineRank = 1 ORDER BY Gender;

-- 14. What is the average rating of each product line?
SELECT productline, ROUND(AVG(rating), 2) AS avg_rating
FROM WalmartSales
GROUP BY productline
ORDER BY avg_rating DESC

-- 15. Number of sales made in each time of the day per weekday (example: Sunday)
SELECT DayName, TimeOfDay, COUNT(*) AS total_sales
FROM WalmartSales
GROUP BY DayName, TimeOfDay

-- 16. Which customer type brings the most revenue?
SELECT customertype, SUM(total) AS total_revenue
FROM WalmartSales
GROUP BY customertype
ORDER BY total_revenue DESC

-- 17. Which city has the largest average tax/VAT percentage?
SELECT city, ROUND(AVG(100 * Tax / NULLIF(UnitPrice * Quantity, 0)), 2) AS avg_tax_percent
FROM WalmartSales
GROUP BY city
ORDER BY avg_tax_percent DESC

-- 18. Which customer type pays the most in VAT?
SELECT customertype, AVG(tax) AS avg_vat
FROM WalmartSales
GROUP BY customertype
ORDER BY avg_vat DESC

-- 19. How many unique customer types are there?
SELECT COUNT(DISTINCT CustomerType) AS CustomerTypes FROM WalmartSales

-- 20. How many unique payment methods are there?
SELECT COUNT(DISTINCT Payment) AS PaymentMethods FROM WalmartSales

-- 21. What is the most common customer type?
SELECT TOP 1 customertype, COUNT(*) AS frequency
FROM WalmartSales
GROUP BY customertype
ORDER BY frequency DESC

-- 22. Which customer type buys the most?
SELECT customertype, COUNT(*) AS total_purchases
FROM WalmartSales
GROUP BY customertype
ORDER BY total_purchases DESC

-- 23. What is the gender of most customers?
SELECT TOP 1 gender, COUNT(*) AS total_customers
FROM WalmartSales
GROUP BY gender
ORDER BY total_customers DESC

-- 24. What is the gender distribution per branch?
SELECT branch, gender, COUNT(*) AS total_customers
FROM WalmartSales
GROUP BY branch, gender
ORDER BY branch

-- 25. Which time of the day do customers give most ratings?
SELECT timeofday, AVG(rating) AS avg_rating
FROM WalmartSales
GROUP BY timeofday
ORDER BY avg_rating DESC

-- 26. Which time of the day do customers give most ratings per branch (example: A)?
SELECT Branch, TimeOfDay, AVG(Rating) AS avg_rating
FROM WalmartSales
GROUP BY Branch, TimeOfDay
ORDER BY Branch, avg_rating DESC

-- 27. Which day of the week has the best average rating?
SELECT dayname, AVG(rating) AS avg_rating
FROM WalmartSales
GROUP BY dayname
ORDER BY avg_rating DESC

-- 28. Which weekday has the most transactions in each branch?
;WITH DailySales AS (
    SELECT Branch, DayName, COUNT(*) AS Sales,
           DENSE_RANK() OVER (PARTITION BY Branch ORDER BY COUNT(*) DESC) AS SalesRank
    FROM WalmartSales GROUP BY Branch, DayName
)
SELECT Branch, DayName, Sales FROM DailySales WHERE SalesRank = 1 ORDER BY Branch;

-- Portfolio figure: compare unit volume with the tax-inclusive invoice total.
SELECT ProductLine, SUM(Quantity) AS Units, SUM(Total) AS Sales,
       DENSE_RANK() OVER (ORDER BY SUM(Quantity) DESC) AS UnitRank,
       DENSE_RANK() OVER (ORDER BY SUM(Total) DESC) AS SalesRank
FROM WalmartSales GROUP BY ProductLine ORDER BY UnitRank;

-- Check the arithmetic before using the data to discuss margins.
SELECT COUNT(*) AS Invoices,
       SUM(CASE WHEN ROUND(Total - Tax, 4) <> ROUND(UnitPrice * Quantity, 4)
                THEN 1 ELSE 0 END) AS TotalMismatches,
       SUM(CASE WHEN ROUND(GrossIncome, 4) <> ROUND(Total - Tax - COGS, 4)
                THEN 1 ELSE 0 END) AS IncomeMismatches
FROM WalmartSales;
