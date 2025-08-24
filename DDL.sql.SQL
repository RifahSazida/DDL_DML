Use master 
Go
IF DB_ID('SaleDB') Is not null
Drop Database SaleDB
Go

Create Database SaleDB
on(
Name='SaleDB_Data_1',
FileName='C:\Program Files\Microsoft SQL Server\MSSQL16.MSSQLSERVER\MSSQL\DATA\SaleDB_Data_1.mdf',
Size=25MB,
MaxSize=100MB,
FileGrowth=5%
)

Log On(
Name='SaleDB_Log_1',
FileName='C:\Program Files\Microsoft SQL Server\MSSQL16.MSSQLSERVER\MSSQL\DATA\SaleDB_Log_1.ldf',
Size=2MB,
MaxSize=25MB,
FileGrowth=1%
)

Use SaleDB
Go

Create Table Supplier(
SupplierId int  Primary Key NONCLUSTERED not null,,
SupplierName Varchar (20) not null,
SupplierPhone Varchar(16) not null
)
CREATE CLUSTERED INDEX IX_SupplierName on Supplier(SupplierName)
----justify----
EXEC sp_helpindex Supplier
-----
Create Table Products(
ProductId int primary key not null,
ProductName Varchar(16) not null,
SupplierId int not null References Supplier(SupplierId)
)
-----
Create Table Customer(
CustomerId Int primary key not null,
FirstName varchar (20) not null,
LastName varchar (20) not null,
ShipAddress Varchar (20) not null,
City Varchar (10) not null
)

------
Drop table if exists Offer
Create Table Offer(
OfferID Int Primary Key not null,
OfferType Varchar (30) not null
)
-----
Create Table Terms(
TermsId int not null primary key,
TermsType Varchar(30) not null
)
-----
Create Table Invoice(
InvoiceId int not null primary key,
TotalAmount int not null,
TermsId int not null References Terms(TermsId),
CustomerId int not null References Customer(CustomerId),
SaleDate date not null
)

---------
Create Table InvoiceDetails (
UnitPrice int not null,
Quantity int not null,
ProductId int not null References Products(ProductId),
OfferId int not null References Offer(OfferId),
InvoiceID int not null References Invoice(InvoiceId),
Primary key (ProductId,InvoiceID)
)


-----------------------------------


CREATE PROC spSelectInsertUpdateDeleteOutputOptionalParamReturn
@operation int =0,
@InvoiceId int,
@TotalAmount money,
@TermsId int,
@CustomerId int,
@SaleDate date,
@Amount money OUTPUT,
@retCount int
AS
BEGIN
if @operation=1
BEGIN
SELECT InvoiceId,TotalAmount,SaleDate FROM  Invoice
END
if @operation=2
BEGIN
BEGIN TRY
BEGIN TRAN
INSERT INTO Invoice values(@InvoiceId,@TotalAmount,@TermsId,@CustomerId,@SaleDate)
COMMIT TRAN
END TRY
BEGIN CATCH
SELECT ERROR_MESSAGE() ErrMessage, ERROR_NUMBER() ErrNumber
ROLLBACK TRAN
END CATCH
END
if @operation=3
BEGIN
UPDATE Invoice SET SaleDate=@SaleDate WHERE InvoiceId=@InvoiceId
END
if @operation=4
BEGIN
DELETE FROM Invoice WHERE InvoiceId=@InvoiceId
END
if @operation=5
BEGIN
SELECT @Amount=TotalAmount FROM Invoice WHERE InvoiceId=@InvoiceId
END
if @operation=6
BEGIN
SELECT @retCount=COUNT(*) FROM Invoice WHERE SaleDate=@SaleDate
RETURN @retCount
END
END


---Procedure calling-----
USE SaleDB
GO
EXEC spSelectInsertUpdateDeleteOutputOptionalParamReturn '1','','','','','','',''
EXEC spSelectInsertUpdateDeleteOutputOptionalParamReturn '2','1007','45000','503','303','2015-06-04','',''
EXEC spSelectInsertUpdateDeleteOutputOptionalParamReturn '3','1007','50000','','','2015-06-04','',''
EXEC spSelectInsertUpdateDeleteOutputOptionalParamReturn '4','1007','','','','','',''
-------------------------------output-----------------
DECLARE @Amount money
EXEC spSelectInsertUpdateDeleteOutputOptionalParamReturn '5','1003','','','','',@Amount OUTPUT,''   
PRINT @Amount
---------------------------Return---------------
DECLARE @count int
EXEC @count=spSelectInsertUpdateDeleteOutputOptionalParamReturn '6','','','','','2015-01-02','',''
SELECT  'Return value '+CONVERT(varchar, @count) AS ReturnValue
-------------
-----view----
CREATE VIEW vu_InvInfoGreaterThan48000
WITH ENCRYPTION,SCHEMABINDING
AS
SELECT c.FirstName,c.City,InvoiceId,TotalAmount
FROM dbo.Invoice i JOIN dbo.Customer c ON i.CustomerId=c.CustomerId
WHERE TotalAmount>48000

---justify----
SELECT * FROM vu_InvInfoGreaterThan48000
---Justify---
exec sp_helptext vu_InvInfoGreaterThan48000
------
-----scalar function----
CREATE FUNCTION GetCustomerName(@CustomerId int)
RETURNS varchar(40)
AS
BEGIN
RETURN(SELECT FirstName FROM Customer WHERE CustomerId=@CustomerId)
END
GO
-----------------calling-----------
SELECT dbo.GetCustomerName(301) AS FirstName
-----
----------table valued---------------------

CREATE FUNCTION GetCustomerInfoByCity(@City varchar(20))
RETURNS TABLE
AS
RETURN
SELECT FirstName,City FROM Customer WHERE City=@City
------------calling---------
SELECT * FROM GetCustomerInfoByCity('Boston')
------
----Multi-statement function----
GO
ALTER FUNCTION fnMultistatement(@Offer varchar(15))
RETURNS @NewOfferTable TABLE
(
OfferId int,
OfferType varchar(30)
)
AS
BEGIN
INSERT INTO @NewOfferTable
SELECT OfferID,OfferType
FROM Offer
WHERE OfferType =@Offer
RETURN
END
-------------Justify-----------
SELECT * FROM fnMultistatement('No Offer')

--After trigger---
CREATE Trigger tr_InsertTerms2
ON Terms
AFTER INSERT
AS
BEGIN
SELECT * FROM inserted
END
--Justify
INSERT INTO Terms VALUES (504,'net due 40')
GO

--For
CREATE Trigger tr_InsertTerms2
ON Terms
FOR INSERT
AS
BEGIN
SELECT * FROM inserted
END
--Justify
INSERT INTO Terms VALUES (504,'net due 40')
GO


--Instead of
CREATE Trigger tr_InsertTerms2
ON Terms
INSTEAD OF INSERT
AS
BEGIN
SELECT * FROM inserted
END
--Justify
INSERT INTO Terms VALUES (504,'net due 40')

GO

CREATE Trigger tr_InsertTerms2
ON Terms
INSTEAD OF DELETE
AS
BEGIN
SELECT * FROM deleted
END

DELETE FROM Terms WHERE TermsID=1
----trigger----

create TRIGGER tr_PreventMultipleRecordUpdateDelete
ON Terms
INSTEAD OF UPDATE, DELETE
AS
BEGIN
SET NOCOUNT ON
IF(SELECT COUNT(*) FROM inserted)>1 OR (SELECT COUNT(*) FROM deleted)>1
BEGIN
RAISERROR('Cannot update or delete more than one record at a time',16,1)
ROLLBACK TRANSACTION
RETURN
END

IF EXISTS(SELECT * FROM inserted)
BEGIN
UPDATE Terms SET TermsType=i.TermsType
FROM Terms t
INNER JOIN inserted i ON t.TermsType=i.TermsType
END
IF EXISTS (SELECT * FROM deleted)
BEGIN
DELETE FROM Terms WHERE  TermsType IN(SELECT TermsType FROM deleted)
END
END
delete from Terms where TermsType='net due 40'