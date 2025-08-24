use SaleDB
go
-----
Insert Into Supplier(SupplierId,SupplierName,SupplierPhone)
Values
(101,'Microsoft','(800)13232'),
(102,'Sony','(800)64644')
----
Insert Into Products(ProductId,ProductName,SupplierId)
Values
(201,'Xbox One',101),
(202,'PlayStation 4',102),
(203,'PsVita',102),
(204,'PlayStation 5',102)
----
Insert Into Customer(CustomerId,FirstName,LastName,ShipAddress,City)
Values
(301,'Roger','Burks','21 Campus Rd','Boston'),
(302,'Alan','Smith','890 Park Av','Denver'),
(303,'Evan','Wilson','28 Rock Av','Denver')

----
Insert Into Offer(OfferID,OfferType)
Values 
(401,'Half-Price Sale'),
(402,'Buy One,Get One'),
(403,'25% Off Sale'),
(404,'Delivery Cost Free'),
(405,'No Offer')
----
Insert Into Terms(TermsId,TermsType)
Values
(501,'Net due 10 days'),
(502,'Net due 15 days'),
(503,'Net due 20 days')
------
Insert Into Invoice(InvoiceId,TotalAmount,TermsId,CustomerId,SaleDate)
values 
(1001,40000,501,301,'2015-01-01'),
(1002,72000,502,302,'2015-01-03'),
(1003,60000,502,303,'2015-01-02'),
(1004,32000,501,303,'2015-03-01'),
(1005,40000,503,302,'2015-04-02'),
(1006,48000,501,301,'2015-05-03')
-----
Insert Into InvoiceDetails(UnitPrice,Quantity,ProductId,OfferId,InvoiceId)
Values
(20000,2,201,401,1001),
(24000,3,202,402,1002),
(20000,3,201,402,1003),
(16000,2,203,403,1004),
(20000,2,201,404,1005),
(24000,2,204,405,1006)
--------
---top 5 InvoiceId record---
select top 5 InvoiceId,SaleDate from Invoice
order by InvoiceId desc
-----AND,OR OPERATOR---
SELECT InvoiceId,SaleDate from Invoice
where (SaleDate>'2015-01-01' and TotalAmount=40000) or TotalAmount>48000
------IN OPERATOR WITH CONCATENATION---
SELECT InvoiceId,SaleDate,c.City FROM
Invoice AS i JOIN Customer AS c
ON i.CustomerId=c.CustomerId
WHERE c.City NOT IN('Boston','Denver')
AND i.SaleDate>'2015-01-01'
-----BETWEEN,AND OPERATOR--
SELECT InvoiceId,SaleDate from Invoice
where SaleDate between '2015-01-01' and '2015-03-01'
------LIKE (SELECTED WORD)
SELECT FirstName,City from Customer where City like 'DEN%'
------LIKE(ALPHABET)
SELECT FirstName,City FROM Customer WHERE FirstName LIKE '[a e i o u]%'
-----LIKE
SELECT FirstName, City,ShipAddress FROM Customer
WHERE City LIKE 'D[B-R]%'
------OFFSET-FETCH
SELECT CustomerId,FirstName,city,ShipAddress from Customer
order by CustomerId
OFFSET 3 ROWS FETCH NEXT 3  ROWS ONLY
-----AGGREGATE FUNCTION
SELECT InvoiceId,SaleDate,AVG(TotalAmount) AS AvgAmount
FROM Invoice
GROUP BY InvoiceId,SaleDate
HAVING AVG(TotalAmount)>2000
----ROLLUP

SELECT ShipAddress,City,COUNT(*) AS CustomerCount
FROM Customer
GROUP BY ShipAddress,City WITH ROLLUP
-----CUBE
SELECT ShipAddress,City,COUNT(*) AS CustomerCount
FROM Customer
GROUP BY ShipAddress,City WITH CUBE
-----

----SUBQUERY
SELECT FirstName, City, ShipAddress FROM Customer WHERE CustomerId IN
(SELECT CustomerId FROM InvoiceDetails)
ORDER BY FirstName
-----EXISTS OPERATOR
SELECT CustomerId,FirstName,ShipAddress
FROM Customer
WHERE EXISTS
(
SELECT * FROM Invoice
WHERE Invoice.CustomerId=Customer.CustomerId
)
-----INSERT
INSERT INTO Customer(CustomerId,FirstName,LastName,ShipAddress,City)
VALUES
('304','rrr','RRR','29 Ramna','Dhaka')
-------DELETE
DELETE FROM Customer WHERE FirstName='rrr'
-----SELECT INTO
SELECT * INTO TermArchive FROM Terms
SELECT * INTO TermCopy FROM Terms
-----MERGE
MERGE TermArchive AS ta
USING  TermCopy AS tc
ON ta.TermsID=tc.TermsID
WHEN MATCHED AND
tc.TermsType IS NOT NULL AND
tc.TermsType>ta.TermsType
THEN UPDATE SET
ta.TermsType=tc.TermsType
WHEN NOT MATCHED THEN
INSERT (TermsType)
VALUES(tc.TermsType)
;


-----GROUPING SETS
SELECT ShipAddress,City,COUNT(*) AS CustomerCount
FROM Customer
WHERE City IN('Boston', 'Denver')
GROUP BY GROUPING SETS(ShipAddress,City )
ORDER BY ShipAddress DESC,City DESC
-----OVER
SELECT InvoiceId, SaleDate, TotalAmount,
SUM(TotalAmount) OVER (Partition BY SaleDate) AS invTotal,
AVG(TotalAmount) OVER (Partition BY SaleDate) AS invAvg
FROM Invoice
-----CORRELATED SUBQUERY
SELECT InvoiceId, SaleDate, TotalAmount
FROM Invoice AS OuterInv WHERE TotalAmount>
(SELECT AVG(TotalAmount) FROM Invoice AS InnerInv
WHERE OuterInv.CustomerId=InnerInv.CustomerId)
----CTE
WITH summary AS
(
SELECT c.FirstName,c.City,SUM(TotalAmount) As InvTotal
FROM Invoice AS i JOIN Customer c ON i.CustomerId=c.CustomerId
GROUP BY c.FirstName,c.City
),
topInv AS
(SELECT s.City, MAX(s.InvTotal) AS MaxAmount FROM summary s GROUP BY s.City)
SELECT s.FirstName,s.InvTotal,t.City,t.MaxAmount
FROM summary s JOIN topInv t ON s.City=t.City
------ANY
SELECT InvoiceId, SaleDate, TotalAmount
FROM Invoice WHERE TotalAmount>ANY
(SELECT TotalAmount FROM Invoice WHERE CustomerId=301)
-----ALL
SELECT InvoiceId, SaleDate, TotalAmount
FROM Invoice WHERE TotalAmount>ALL
(SELECT TotalAmount FROM Invoice WHERE CustomerId=301)
-----SOME
SELECT InvoiceId, SaleDate, TotalAmount
FROM Invoice WHERE TotalAmount>SOME
(SELECT TotalAmount FROM Invoice WHERE CustomerId=301)
----Built-in functions---
---CHOOSE----
SELECT InvoiceId,TermsID ,
CHOOSE(TermsID,'10 days','20 days','30 days','60 days','90 days') AS NetDues
FROM Invoice

-----
------DATEDIFF----

SELECT InvoiceId,SaleDate,GETDATE() CurrentDate,
DATEDIFF(day,SaleDate,GETDATE()) DayDiff,
DATEDIFF(month,SaleDate,GETDATE()) MonthDiff,
DATEDIFF(year,SaleDate,GETDATE()) YearDiff
FROM Invoice
------
---------DATEADD---------
SELECT InvoiceId,SaleDate,DATEADD(month,1,SaleDate) NewAddDate,
DATEADD(month,-1,SaleDate) NewSubtractDate
FROM Invoice
-----
------CASE------
SELECT InvoiceId,TermsID,
CASE TermsID
WHEN 1 THEN '10 days'
WHEN 2 THEN '20 days'
WHEN 3 THEN '30 days'
END tdescription
FROM Invoice
-----
------Search case---
SELECT InvoiceId,SaleDate ,
CASE
WHEN DATEDIFF(year,SaleDate, GETDATE())>4
THEN 'Over 4 Years'
WHEN DATEDIFF(year,SaleDate, GETDATE())>0
THEN 'Over 1 Years to 4 years'
ELSE 'Current'
END AS dateStatus
FROM Invoice
------
----NTILE---
SELECT TermsType,
NTILE(2) OVER (ORDER BY TermsID) AS Tile2,
NTILE(3) OVER (ORDER BY TermsID) AS Tile3,
NTILE(4) OVER (ORDER BY TermsID) AS Tile4,
NTILE(5) OVER (ORDER BY TermsID) AS Tile5
FROM Terms
------cast---
SELECT SaleDate,TotalAmount,
CAST(SaleDate AS varchar) strInvDate,
CAST(TotalAmount AS varchar) strInvToatl,
CAST(TotalAmount AS int) intInvToatl
FROM Invoice
-----convert---
SELECT SaleDate,TotalAmount,
CONVERT(varchar , SaleDate) strInvDate,
CONVERT(varchar,SaleDate,1) strInvDate1,
CONVERT(varchar,SaleDate,107) strInvDate2 ,
CONVERT(varchar,TotalAmount) strInvTotal1,
CONVERT(varchar,TotalAmount,1) strInvTotal2
FROM Invoice
---TRY_CONVERT
SELECT SaleDate,TotalAmount,
TRY_CONVERT(varchar , SaleDate) strInvDate,
TRY_CONVERT(varchar,SaleDate,1) strInvDate1,
TRY_CONVERT(varchar,SaleDate,107) strInvDate2 ,
TRY_CONVERT(varchar,TotalAmount) strInvTotal1,
TRY_CONVERT(varchar,TotalAmount,1) strInvTotal2,
TRY_CONVERT(date, 'Feb 29 2018') AS InvalidDate
FROM Invoice
----COALESCE----
SELECT c.FirstName,i.TotalAmount ,
COALESCE(CAST(i.TotalAmount AS varchar),'No Invoice') InvStatus
FROM Invoice i RIGHT JOIN Customer c ON i.CustomerId=c.CustomerId

-----Ranking Function-------
-----ROW_NUMBER()----
SELECT CustomerId,ROW_NUMBER() OVER(ORDER BY FirstName)  AS RowNumber,FirstName FROM Customer
---RANK()------
SELECT InvoiceId,TotalAmount,  RANK() OVER ( ORDER BY TotalAmount  DESC) AS RankNo FROM Invoice
---DENSERANK()------
SELECT InvoiceId,TotalAmount,  DENSE_RANK() OVER ( ORDER BY TotalAmount) AS DenseRankNo FROM Invoice
---IIF----
SELECT CustomerId,SUM(TotalAmount) AS SumTotal,
IIF(SUM(TotalAmount)>1000,'High','Low') AS InvRange
FROM Invoice
GROUP BY CustomerId
ORDER BY SUM(TotalAmount) DESC
----FIRST_VALUE------
SELECT InvoiceId,TotalAmount,CustomerId,SaleDate,FIRST_VALUE(TotalAmount) OVER (PARTITION BY CustomerId ORDER BY SaleDate) AS FirstValue FROM Invoice
---LAST_VALUE---
SELECT InvoiceId,TotalAmount,CustomerId,SaleDate,LAST_VALUE(TotalAmount) OVER (PARTITION BY CustomerId ORDER BY SaleDate DESC) AS LastValue FROM Invoice
---LEAD----
SELECT InvoiceId,SaleDate,TotalAmount ,CustomerId,LEAD(TotalAmount) OVER (PARTITION BY CustomerId ORDER BY SaleDate) AS LeadAmount FROM Invoice
---LEG---
SELECT InvoiceID,SaleDate,TotalAmount ,CustomerId,LAG(TotalAmount) OVER (PARTITION BY CustomerId ORDER BY SaleDate) AS LeadAmount FROM Invoice
--CUME_DIST()---
SELECT InvoiceId,SaleDate,TotalAmount,CUME_DIST() OVER (PARTITION BY InvoiceId ORDER BY TotalAmount) Cumulative_Distribution FROM Invoice
----
----grouping-------
SELECT
CASE
WHEN GROUPING(City) = 1 THEN 'All'
ELSE City
END AS City,
CASE
WHEN GROUPING(ShipAddress) = 1 THEN 'All'
ELSE ShipAddress
END AS ShipAddress,
COUNT(*) AS QtyVendors
FROM Customer
WHERE City IN (' Boston', 'Denver')
GROUP BY ShipAddress, City WITH ROLLUP
ORDER BY ShipAddress DESC, City DESC;
---------PERCENT_RANK----
SELECT
  TotalAmount,
  ROUND(PERCENT_RANK() OVER (ORDER BY TotalAmount),2) AS percent_rank
FROM Invoice;
---------PERCENTILE_DISC------
SELECT
  CustomerId,  PERCENTILE_DISC(0.75)
  WITHIN GROUP (ORDER BY TotalAmount)
  OVER (PARTITION BY CustomerId) AS percentile_75_disc
FROM Invoice;
--------PERCENTILE_CONT--------
SELECT CustomerId,PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY TotalAmount)
OVER (PARTITION BY CustomerId)
AS percentile_75_cont
FROM Invoice;
--------------Case---------

SELECT
TotalAmount,
CASE  
WHEN TotalAmount < 1000 THEN 'Low'
WHEN TotalAmount BETWEEN 1000 AND 5000 THEN 'Medium'
ELSE 'High'
END AS InvStatus
FROM Invoice;