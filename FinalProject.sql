USE CSC341_Project_dwade006;

--Drop tables (if any)
DROP TABLE IF EXISTS PriceChangeLog;
DROP TABLE IF EXISTS OrderDetails;
DROP TABLE IF EXISTS Orders;
DROP TABLE IF EXISTS Addresses;
DROP TABLE IF EXISTS Products;
DROP TABLE IF EXISTS Customers;

--Drop sprocs (if any)
DROP PROCEDURE IF EXISTS spProductsDelete;
DROP PROCEDURE IF EXISTS spProductsUpdate;
DROP PROCEDURE IF EXISTS spProductsSelect;
DROP PROCEDURE IF EXISTS spProductsInsert;

DROP PROCEDURE IF EXISTS spAddressSelect;
DROP PROCEDURE IF EXISTS spAddressInsert;
DROP PROCEDURE IF EXISTS spAddressUpdate;
DROP PROCEDURE IF EXISTS spAddressDelete;

DROP PROCEDURE IF EXISTS spCustomersSelect;
DROP PROCEDURE IF EXISTS spCustomersInsert;
DROP PROCEDURE IF EXISTS spCustomersUpdate;
DROP PROCEDURE IF EXISTS spCustomersDelete;

DROP PROCEDURE IF EXISTS spOrderDetailsSelect;
DROP PROCEDURE IF EXISTS spOrderDetailsInsert;
DROP PROCEDURE IF EXISTS spOrderDetailsUpdate;
DROP PROCEDURE IF EXISTS spOrderDetailsDelete;

DROP PROCEDURE IF EXISTS spOrdersSelect;
DROP PROCEDURE IF EXISTS spOrdersInsert;
DROP PROCEDURE IF EXISTS spOrdersUpdate;
DROP PROCEDURE IF EXISTS spOrdersDelete;

--Drop triggers (if any)
DROP TRIGGER IF EXISTS trg_TrackPriceChanges;
DROP TRIGGER IF EXISTS trg_OrdersRequireAddress;

--Drop views (if any)
DROP VIEW IF EXISTS ShipTo;
DROP VIEW IF EXISTS DomesticAddresses;
DROP VIEW IF EXISTS Purchases;

--Create Tables
-- Lookup Table: Customers
CREATE TABLE Customers (
    CustomerID INT IDENTITY(1,1) NOT NULL,
    Email VARCHAR(50) NOT NULL, 
    FirstName VARCHAR(30) NOT NULL,
    LastName VARCHAR(30) NOT NULL,
    PRIMARY KEY (CustomerID), 
    CONSTRAINT CHK_FirstName CHECK (FirstName NOT LIKE '%[^a-zA-Z ''-]%'),
    CONSTRAINT CHK_LastName CHECK (LastName NOT LIKE '%[^a-zA-Z ''-]%')
);

--Customer Address Table. The reason addresses are not in the customers table is because one customer can have many addresses, for example, a PO Box and a residential address.
CREATE TABLE Addresses (
    AddressID INT IDENTITY(1,1) NOT NULL,
    CustomerID INT NOT NULL,
    AddressLine1 VARCHAR(50) NOT NULL,
    AddressLine2 VARCHAR(50), -- can be null, not every address needs a line 2
    Town VARCHAR(30) NOT NULL,
    StateName VARCHAR(30) NOT NULL,
    PostalCode VARCHAR(10) NOT NULL, -- allows letters and longer than 5 chars to account for other countries' postal codes (international shipping)
    Country VARCHAR(30) NOT NULL,
    CONSTRAINT FK_Addresses_Customers FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID)
        ON DELETE CASCADE
);

-- Lookup Table: Products
CREATE TABLE Products (
    ProductID INT IDENTITY(1,1) NOT NULL, 
    ProductName VARCHAR(25) NOT NULL,
    ProductPrice MONEY NOT NULL DEFAULT 0.00,
    PRIMARY KEY (ProductID),
    CONSTRAINT CHK_ProductPrice CHECK (ProductPrice >= 0.00)
    --CONSTRAINT CHK_ProductID CHECK (ProductID LIKE '[A-Z][A-Z][0-9][0-9][0-9]')
);

-- Log Table: PriceChangeLog
CREATE TABLE PriceChangeLog (
    ChangeID INT IDENTITY(1,1) NOT NULL,
    ProductID INT NOT NULL,
    OldPrice MONEY NOT NULL,
    NewPrice MONEY NOT NULL,
    PRIMARY KEY (ChangeID),
    CONSTRAINT CHK_OldPrice CHECK (OldPrice >= 0.00),
    CONSTRAINT CHK_NewPrice CHECK (NewPrice >= 0.00)
);

-- Master Table: Orders
CREATE TABLE Orders ( 
    OrderID INT IDENTITY(1,1) NOT NULL, 
    OrderDate DATE NOT NULL CONSTRAINT DF_Date DEFAULT GETDATE(),
    CustomerID INT NOT NULL,
    PRIMARY KEY (OrderID),
    CONSTRAINT FK_Orders_Customers FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID)
    --CONSTRAINT CHK_OrderID CHECK (OrderID LIKE '[A-Z][A-Z][A-Z][0-9][0-9][0-9]')
);

-- Detail Table: OrderDetails
CREATE TABLE OrderDetails (
    DetailID INT IDENTITY(1,1) NOT NULL, 
    OrderID INT NOT NULL,
    ProductID INT NOT NULL, 
    Quantity INT NOT NULL DEFAULT 0, 
    TotalCost MONEY NOT NULL DEFAULT 0.00,
    PRIMARY KEY (DetailID),
    CONSTRAINT FK_OrderDetails_Orders FOREIGN KEY (OrderID) REFERENCES Orders(OrderID)
        ON DELETE CASCADE 
        ON UPDATE CASCADE,
    CONSTRAINT FK_OrderDetails_Products FOREIGN KEY (ProductID) REFERENCES Products(ProductID),
    CONSTRAINT CHK_Quantity CHECK (Quantity >= 0),
    CONSTRAINT CHK_TotalCost CHECK (TotalCost >= 0.00)
);
GO

-- Indexes
CREATE INDEX IX_OrderID
    ON Orders(OrderID);
CREATE INDEX IX_OrderDetailsID
    ON OrderDetails(DetailID);
CREATE INDEX IX_CustomerID
    ON Customers(CustomerID);
CREATE INDEX IX_ProductID
    ON Products(ProductID);
GO

-- VIEWS
CREATE VIEW ShipTo
AS
Select FirstName, LastName FROM Customers c
JOIN Addresses a ON c.CustomerID = a.CustomerID
GROUP BY FirstName, LastName;
GO

CREATE VIEW DomesticAddresses
AS
SELECT * FROM Addresses
WHERE Country = 'USA';
GO

CREATE VIEW Purchases
WITH Schemabinding
AS
SELECT FirstName + ' ' + LastName AS Customer, o.OrderDate, p.ProductName, p.ProductPrice, a.AddressLine1, a.AddressLine2, a.Town + ' ' + a.StateName + ' ' + a.PostalCode + ' ' + Country AS Address
FROM CUSTOMERS c
LEFT JOIN Orders o ON o.CustomerID = c.CustomerID
LEFT JOIN OrderDetails d ON d.OrderID = o.OrderID
LEFT JOIN Addresses a ON a.CustomerID = C.CustomerID
LEFT JOIN Products p ON p.ProductID = d.ProductID
GROUP BY FirstName, LastName,o.OrderDate, AddressLine1, AddressLine2, Town, StateName, PostalCode, Country, ProductName, ProductPrice;
GO

--SPROCS
-- Select customer from database
CREATE PROCEDURE spCustomersSelect
AS
    SELECT * FROM Customers;
GO
-- Write new customer to database
CREATE PROCEDURE spCustomersInsert
    @CustomerID INT OUTPUT,
    @fName varchar(30),
    @lName varchar(30),
    @email varchar(50)
AS
    INSERT INTO Customers(FirstName, LastName, Email)
    VALUES
        (@fName, @lName, @email);
    SET @CustomerID = SCOPE_IDENTITY();
GO 

-- Update Customer Data
CREATE PROCEDURE spCustomersUpdate
    @CustomerID INT,
    @fName varchar(30),
    @lName varchar(30),
    @email varchar(50)
AS
    UPDATE Customers
    SET Email = @email,
        FirstName = @FName,
        LastName = @lName
    WHERE
        CustomerID = @CustomerID
GO

-- Delete Customer Data
Create Procedure spCustomersDelete
    @CustomerID INT
AS
BEGIN TRY
    DELETE FROM Customers
    WHERE @CustomerID = CustomerID;
END TRY
BEGIN CATCH
 IF ERROR_NUMBER() = 547
    BEGIN
        PRINT 'Cannot delete this record because it is referenced by another table.';
    END
END CATCH
GO

--Select Address
CREATE PROCEDURE spAddressSelect
AS
    SELECT * FROM Addresses;
GO

-- Add address
CREATE PROCEDURE spAddressInsert
    @AddressID INT OUTPUT,
    @CustomerID INT,
    @AddressLine1 varchar(50),
    @AddressLine2 varchar(50),
    @Town varchar(30),
    @State varchar(30),
    @PostalCode varchar(10),
    @Country varchar(30)

AS
    INSERT INTO Addresses(CustomerID, AddressLine1, AddressLine2, Town, StateName, PostalCode, Country)
    VALUES
    (@CustomerID, @AddressLine1, @AddressLine2, @Town, @State, @PostalCode, @Country)

    SET @AddressID = SCOPE_IDENTITY();
GO

-- Update Address
CREATE PROCEDURE spAddressUpdate
    @AddressID INT,
    @CustomerID INT,
    @AddressLine1 varchar(50),
    @AddressLine2 varchar(50),
    @Town varchar(30),
    @State varchar(30),
    @PostalCode varchar(10),
    @Country varchar(30)
AS
    UPDATE Addresses
    SET AddressLine1 = @AddressLine1,
        AddressLine2 = @AddressLine2,
        Town = @Town,
        StateName = @State,
        PostalCode = @PostalCode,
        Country = @Country
    WHERE @AddressID = AddressID
GO

-- Delete Address Data
Create Procedure spAddressDelete
    @AddressID INT
AS
BEGIN TRY
    DELETE FROM Addresses
    WHERE @AddressID = AddressID;
END TRY
BEGIN CATCH -- Prevent FK violation
 IF ERROR_NUMBER() = 547
    BEGIN
        PRINT 'Cannot delete this record because it is referenced by another table.';
    END
END CATCH
GO

--Select Product
CREATE PROCEDURE spProductsSelect
AS
    SELECT * FROM Products;
GO

--Insert Product
CREATE PROCEDURE spProductsInsert
    @ProductID INT OUTPUT,
    @ProductName varchar(50),
    @ProductPrice Money
AS
    INSERT INTO Products(ProductName,ProductPrice)
    VALUES
        (@ProductName, @ProductPrice)
    SET @ProductID = SCOPE_IDENTITY();
GO

-- Update Product
CREATE PROCEDURE spProductsUpdate
    @ProductID INT,
    @ProductName varchar(50),
    @ProductPrice Money
AS
    UPDATE Products
    SET ProductName = @ProductName,
        ProductPrice = @ProductPrice
    WHERE @ProductID = ProductID;
GO

--Delete Product
CREATE PROCEDURE spProductsDelete
    @ProductID INT
AS
    BEGIN TRY
    DELETE FROM Products
    WHERE @ProductID = ProductID;
END TRY
BEGIN CATCH -- Prevent FK violation
 IF ERROR_NUMBER() = 547
    BEGIN
        PRINT 'Cannot delete this record because it is referenced by another table.';
    END
END CATCH
GO

-- Select Orders
CREATE PROCEDURE spOrdersSelect
AS
    SELECT * FROM ORDERS;
GO

-- INSERT Orders
Create PROCEDURE spOrdersInsert
    @OrderID INT OUTPUT,
    @OrderDate DATE,
    @CustomerID INT
AS
    INSERT INTO Orders (OrderDate, CustomerID)
    VALUES(@OrderDate, @CustomerID)
    -- trg_OrdersRequireAddress does the real insert in a nested scope,
    -- so SCOPE_IDENTITY() would return NULL here - use @@IDENTITY instead.
    SET @OrderID = @@IDENTITY;
GO

-- Update Order
Create Procedure spOrdersUpdate
    @CustomerID INT,
    @OrderDate DATE,
    @OrderID INT
AS
    UPDATE Orders
    SET OrderDate = @OrderDate,
        CustomerID = @CustomerID
    WHERE OrderID = @OrderID
GO

--Delete Order
CREATE PROCEDURE spOrdersDelete
    @OrderID INT
AS
    BEGIN TRY
    DELETE FROM Orders
    WHERE @OrderID = OrderID;
END TRY
BEGIN CATCH -- Prevent FK violation
 IF ERROR_NUMBER() = 547
    BEGIN
        PRINT 'Cannot delete this record because it is referenced by another table.';
    END
END CATCH
GO

--OrderDetails Select
CREATE PROCEDURE spOrderDetailsSelect
AS
    SELECT * FROM OrderDetails;
GO

-- OrderDetails Insert
CREATE PROCEDURE spOrderDetailsInsert
    @DetailID INT OUTPUT,
    @OrderID INT,
    @ProductID INT,
    @Quantity INT,
    @TotalCost MONEY
AS
    INSERT INTO OrderDetails (OrderID, ProductID, Quantity, TotalCost)
    VALUES
        (@OrderID, @ProductID, @Quantity, @TotalCost)
    SET @DetailID = SCOPE_IDENTITY();
GO

-- OrderDetails Update
CREATE PROCEDURE spOrderDetailsUpdate
    @DetailID INT,
    @OrderID INT,
    @ProductID INT,
    @Quantity INT,
    @TotalCost MONEY
AS
    UPDATE OrderDetails
    SET OrderID = @OrderID,
        ProductID = @ProductID,
        Quantity = @Quantity,
        TotalCost = @TotalCost
    WHERE DetailID = @DetailID
GO

-- OrderDetails Delete
CREATE PROCEDURE spOrderDetailsDelete
    @DetailID INT
AS
BEGIN TRY
    DELETE FROM OrderDetails
    WHERE @DetailID = DetailID;
END TRY
BEGIN CATCH -- Prevent FK violation
 IF ERROR_NUMBER() = 547
    BEGIN
        PRINT 'Cannot delete this record because it is referenced by another table.';
    END
END CATCH
GO

-- Log all price changes in a table
CREATE TRIGGER trg_TrackPriceChanges
ON Products
AFTER UPDATE
AS
BEGIN
    IF UPDATE(ProductPrice)
    BEGIN
        INSERT INTO PriceChangeLog (ProductID, OldPrice, NewPrice)
        SELECT 
            i.ProductID,
            d.ProductPrice AS OldPrice,
            i.ProductPrice AS NewPrice
        FROM inserted i
        INNER JOIN deleted d ON i.ProductID = d.ProductID;
    END
END;
GO

-- Block the whole batch if any row being inserted belongs to a customer with no address on file. CHECK constraints can't do this because they can't look at another table.
CREATE TRIGGER trg_OrdersRequireAddress
ON Orders
INSTEAD OF INSERT
AS
BEGIN
    IF EXISTS (
        SELECT 1
        FROM inserted i
        WHERE NOT EXISTS (
            SELECT 1 FROM Addresses a WHERE a.CustomerID = i.CustomerID
        )
    )
    BEGIN
        RAISERROR('Cannot place an order for a customer with no address on file.', 16, 1);
        RETURN;
    END

    -- Every customer in this batch has an address on file - do the real insert
    INSERT INTO Orders (OrderDate, CustomerID)
    SELECT OrderDate, CustomerID
    FROM inserted;
END;
GO

-- SEED DATA
-- Inserted in FK dependency order: parents before children.
-- Customers -> Addresses -> Products -> PriceChangeLog -> Orders -> OrderDetails
 
-- Customers (parent table, no dependencies)
INSERT INTO Customers (Email, FirstName, LastName) VALUES
('alice.johnson@example.com', 'Alice', 'Johnson'),
('bob.smith@example.com', 'Bob', 'Smith'),
('carla.diaz@example.com', 'Carla', 'Diaz'),
('daniel.oconnor@example.com', 'Daniel', 'O''Connor'),
('emma.wright@example.com', 'Emma', 'Wright'),
('frank.lee@example.com', 'Frank', 'Lee'),
('grace.kim@example.com', 'Grace', 'Kim'),
('henry.smithjones@example.com', 'Henry', 'Smith-Jones'),
('isabel.rossi@example.com', 'Isabel', 'Rossi'),
('jack.turner@example.com', 'Jack', 'Turner');
 
-- Addresses (depends on Customers). Customer 1 gets two addresses to
-- demonstrate the one-customer-to-many-addresses design (see comment
-- on the Addresses table above). Every customer has at least one row
-- here, since trg_OrdersRequireAddress requires it for the Orders below.
INSERT INTO Addresses (CustomerID, AddressLine1, AddressLine2, Town, StateName, PostalCode, Country) VALUES
(1, '12 Maple Street', NULL, 'Springfield', 'Illinois', '62701', 'USA'),
(1, 'PO Box 884', NULL, 'Springfield', 'Illinois', '62705', 'USA'),
(2, '48 Oak Avenue', 'Apt 3B', 'Columbus', 'Ohio', '43215', 'USA'),
(3, '900 River Road', NULL, 'Austin', 'Texas', '73301', 'USA'),
(4, '15 Shannon Lane', NULL, 'Dublin', 'Leinster', 'D01', 'Ireland'),
(5, '221 Baker Street', NULL, 'London', 'Greater London', 'NW1', 'United Kingdom'),
(6, '77 Sunset Blvd', 'Unit 12', 'Los Angeles', 'California', '90028', 'USA'),
(7, '34 Han River Road', NULL, 'Seoul', 'Seoul', '04524', 'South Korea'),
(8, '6 Bridge Street', NULL, 'Manchester', 'Greater Manchester', 'M1', 'United Kingdom'),
(9, '10 Via Roma', NULL, 'Milan', 'Lombardy', '20121', 'Italy'),
(10, '500 Pine Street', NULL, 'Seattle', 'Washington', '98101', 'USA');
 
-- Products (parent table, no dependencies)
INSERT INTO Products (ProductName, ProductPrice) VALUES
('Wireless Mouse', 19.99),
('Mechanical Keyboard', 79.99),
('USB-C Hub', 34.50),
('27" Monitor', 249.99),
('Laptop Stand', 29.95),
('Webcam 1080p', 45.00),
('Noise Cancel Headset', 129.99),
('Desk Lamp LED', 22.75),
('External SSD 1TB', 109.99),
('Bluetooth Speaker', 59.99);
 
-- PriceChangeLog references Products by ProductID but has no formal FK.
-- In normal operation this table is populated by trg_TrackPriceChanges
-- when someone updates Products.ProductPrice; here it's seeded directly
-- with the "previous" price that led to each product's current price above.
INSERT INTO PriceChangeLog (ProductID, OldPrice, NewPrice) VALUES
(1, 24.99, 19.99),
(2, 89.99, 79.99),
(3, 39.99, 34.50),
(4, 269.99, 249.99),
(5, 32.95, 29.95),
(6, 49.99, 45.00),
(7, 139.99, 129.99),
(8, 25.00, 22.75),
(9, 119.99, 109.99),
(10, 64.99, 59.99);
 
-- Orders (depends on Customers, and - via trg_OrdersRequireAddress - on
-- Addresses). Inserted one row per statement rather than one multi-row
-- INSERT: the trigger's real insert is "SELECT ... FROM inserted", and a
-- SELECT-based insert doesn't guarantee identity assignment matches the
-- order rows were written in, the way a literal VALUES list does. One
-- statement per row keeps OrderID 1-10 predictable for OrderDetails below.
INSERT INTO Orders (OrderDate, CustomerID) VALUES ('2026-01-05', 1);
INSERT INTO Orders (OrderDate, CustomerID) VALUES ('2026-01-12', 2);
INSERT INTO Orders (OrderDate, CustomerID) VALUES ('2026-02-01', 3);
INSERT INTO Orders (OrderDate, CustomerID) VALUES ('2026-02-14', 1);
INSERT INTO Orders (OrderDate, CustomerID) VALUES ('2026-03-03', 4);
INSERT INTO Orders (OrderDate, CustomerID) VALUES ('2026-03-20', 5);
INSERT INTO Orders (OrderDate, CustomerID) VALUES ('2026-04-02', 6);
INSERT INTO Orders (OrderDate, CustomerID) VALUES ('2026-04-18', 7);
INSERT INTO Orders (OrderDate, CustomerID) VALUES ('2026-05-01', 8);
INSERT INTO Orders (OrderDate, CustomerID) VALUES ('2026-05-15', 9);
 
-- OrderDetails (depends on Orders and Products). Quantity * unit price
-- is computed by hand to match TotalCost for each row.
INSERT INTO OrderDetails (OrderID, ProductID, Quantity, TotalCost) VALUES
(1, 1, 2, 39.98),   -- 2 x Wireless Mouse
(2, 2, 1, 79.99),   -- 1 x Mechanical Keyboard
(3, 4, 1, 249.99),  -- 1 x 27" Monitor
(4, 3, 3, 103.50),  -- 3 x USB-C Hub
(5, 6, 1, 45.00),   -- 1 x Webcam 1080p
(6, 7, 1, 129.99),  -- 1 x Noise Cancel Headset
(7, 5, 2, 59.90),   -- 2 x Laptop Stand
(8, 9, 1, 109.99),  -- 1 x External SSD 1TB
(9, 8, 4, 91.00),   -- 4 x Desk Lamp LED
(10, 10, 2, 119.98); -- 2 x Bluetooth Speaker
GO