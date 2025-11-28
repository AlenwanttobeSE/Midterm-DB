-- ============================================================
-- CoffeeShopDB - Midterm Project
-- Team Members: Intrayut Raksasab (PM)
-- Topic: SPROCs (Stored Procedures)
-- ============================================================

DROP DATABASE IF EXISTS CoffeeShopDB;
CREATE DATABASE CoffeeShopDB;
USE CoffeeShopDB;

-- ============================================================
-- TABLE: Customer
-- ============================================================

CREATE TABLE Customer (
    CustomerID INT AUTO_INCREMENT,
    FirstName VARCHAR(50) NOT NULL,
    LastName VARCHAR(50) NOT NULL,
    Email VARCHAR(100) NOT NULL,
    Phone CHAR(10),
    CONSTRAINT PK_Customer PRIMARY KEY (CustomerID),
    CONSTRAINT UQ_Customer_Email UNIQUE (Email)
);

-- ============================================================
-- TABLE: Category
-- ============================================================

CREATE TABLE Category (
    CategoryID INT AUTO_INCREMENT,
    CategoryName VARCHAR(50) NOT NULL,
    Description VARCHAR(255),
    CONSTRAINT PK_Category PRIMARY KEY (CategoryID),
    CONSTRAINT UQ_Category_Name UNIQUE (CategoryName)
);

-- ============================================================
-- TABLE: Coffee
-- ============================================================

CREATE TABLE Coffee (
    CoffeeID INT AUTO_INCREMENT,
    CoffeeName VARCHAR(100) NOT NULL,
    CategoryID INT NOT NULL,
    Price DECIMAL(6,2) NOT NULL,
    Stock INT DEFAULT 0,
    CONSTRAINT PK_Coffee PRIMARY KEY (CoffeeID),
    CONSTRAINT FK_Coffee_Category FOREIGN KEY (CategoryID)
        REFERENCES Category(CategoryID),
    CONSTRAINT CK_Coffee_Price CHECK (Price > 0)
);

-- ============================================================
-- TABLE: OrderTable  (contains modeling field "Status")
-- ============================================================

CREATE TABLE OrderTable (
    OrderID INT AUTO_INCREMENT,
    CustomerID INT NOT NULL,
    OrderDate DATETIME DEFAULT CURRENT_TIMESTAMP,
    Total DECIMAL(8,2) DEFAULT 0.00,
    Status VARCHAR(20) DEFAULT 'Pending',
    CONSTRAINT PK_OrderTable PRIMARY KEY (OrderID),
    CONSTRAINT FK_OrderTable_Customer FOREIGN KEY (CustomerID)
        REFERENCES Customer(CustomerID)
);

-- ============================================================
-- TABLE: OrderDetail (Bridge Table for Many-to-Many)
-- ============================================================

CREATE TABLE OrderDetail (
    OrderDetailID INT AUTO_INCREMENT,
    OrderID INT NOT NULL,
    CoffeeID INT NOT NULL,
    Quantity INT DEFAULT 1,
    LineTotal DECIMAL(8,2),
    CONSTRAINT PK_OrderDetail PRIMARY KEY (OrderDetailID),
    CONSTRAINT FK_OrderDetail_OrderTable FOREIGN KEY (OrderID)
        REFERENCES OrderTable(OrderID),
    CONSTRAINT FK_OrderDetail_Coffee FOREIGN KEY (CoffeeID)
        REFERENCES Coffee(CoffeeID),
    CONSTRAINT CK_OrderDetail_Quantity CHECK (Quantity > 0)
);

-- ============================================================
-- INSERT DATA 
-- ============================================================

-- Customers 
INSERT INTO Customer (FirstName, LastName, Email, Phone) VALUES
('Intrayut', 'Raksasab', 'int@example.com', '1234567890'),
('Jade', 'Fisher', 'jade@example.com', '1234567891'),
('Bob', 'Lee', 'bob@example.com', '1234567892'),
('Amy', 'Chan', 'amy@example.com', '1234567893'),
('Tom', 'Park', 'tom@example.com', '1234567894'),
('Sara', 'Kim', 'sara@example.com', '1234567895'),
('Mike', 'Brown', 'mike@example.com', '1234567896'),
('Lisa', 'Tran', 'lisa@example.com', '1234567897'),
('Kevin', 'Hall', 'kevin@example.com', '1234567898'),
('Anna', 'Lopez', 'anna@example.com', '1234567899');

-- Categories
INSERT INTO Category (CategoryName, Description) VALUES
('Espresso', 'Espresso shots'),
('Latte', 'Milk coffees'),
('Mocha', 'Chocolate coffee'),
('Tea', 'Teas and herbal drinks'),
('Pastry', 'Bakery items'),
('Iced Coffee', 'Cold drinks'),
('Sandwich', 'Light meals'),
('Smoothie', 'Fruit blends'),
('Specialty', 'Limited items'),
('Seasonal', 'Season-only items');

-- Coffee Items
INSERT INTO Coffee (CoffeeName, CategoryID, Price, Stock) VALUES
('Single Espresso', 1, 2.50, 50),
('Double Espresso', 1, 3.75, 40),
('Vanilla Latte', 2, 4.50, 35),
('Caramel Latte', 2, 4.75, 30),
('Mocha Classic', 3, 4.95, 25),
('Green Tea', 4, 2.25, 60),
('Butter Croissant', 5, 2.75, 20),
('Iced Americano', 6, 3.25, 50),
('Ham Sandwich', 7, 5.50, 15),
('Berry Smoothie', 8, 4.95, 10);

-- Orders
INSERT INTO OrderTable (CustomerID, Total, Status) VALUES
(1, 5.00, 'Pending'),
(2, 4.50, 'Pending'),
(3, 8.25, 'Paid'),
(4, 3.25, 'Pending'),
(5, 7.50, 'Paid'),
(6, 6.00, 'Pending'),
(7, 2.50, 'Pending'),
(8, 9.75, 'Paid'),
(9, 3.00, 'Pending'),
(10, 4.00, 'Pending');

-- Order Details
INSERT INTO OrderDetail (OrderID, CoffeeID, Quantity, LineTotal) VALUES
(1, 1, 1, 2.50),
(1, 7, 1, 2.50),
(2, 3, 1, 4.50),
(3, 5, 1, 4.95),
(3, 6, 1, 2.25),
(4, 8, 1, 3.25),
(5, 9, 1, 5.50),
(6, 2, 1, 3.75),
(7, 1, 1, 2.50),
(8, 10, 1, 4.95);

-- ============================================================
-- STORED PROCEDURES (Beginner Friendly)
-- ============================================================

DELIMITER $$

-- This SP creates a new order for a customer
CREATE PROCEDURE sp_CreateOrder(IN p_CustomerID INT)
BEGIN
    INSERT INTO OrderTable (CustomerID, Total, Status)
    VALUES (p_CustomerID, 0.00, 'Pending');
END $$

-- This SP adds an item to an order and updates total
CREATE PROCEDURE sp_AddOrderItem(
    IN p_OrderID INT,
    IN p_CoffeeID INT,
    IN p_Quantity INT
)
BEGIN
    DECLARE v_Price DECIMAL(6,2);
    DECLARE v_LineTotal DECIMAL(8,2);

    SELECT Price INTO v_Price FROM Coffee WHERE CoffeeID = p_CoffeeID;
    SET v_LineTotal = v_Price * p_Quantity;

    INSERT INTO OrderDetail (OrderID, CoffeeID, Quantity, LineTotal)
    VALUES (p_OrderID, p_CoffeeID, p_Quantity, v_LineTotal);

    UPDATE OrderTable
    SET Total = Total + v_LineTotal
    WHERE OrderID = p_OrderID;
END $$

DELIMITER ;

-- ============================================================
-- VERIFICATION QUERIES (required)
-- ============================================================

-- PK check
SELECT TABLE_NAME, COLUMN_NAME
FROM INFORMATION_SCHEMA.KEY_COLUMN_USAGE
WHERE CONSTRAINT_NAME = 'PRIMARY'
  AND TABLE_SCHEMA = 'coffeeshopdb';

-- FK check
SELECT  
    table_name AS 'Table',
    column_name AS 'Column',
    constraint_name AS 'Constraint',
    referenced_table_name AS 'Referenced Table',
    referenced_column_name AS 'Referenced Column'
FROM  
    information_schema.key_column_usage
WHERE  
    referenced_table_name IS NOT NULL
    AND table_schema = 'coffeeshopdb';

-- UNIQUE check
SELECT  
    TC.TABLE_NAME,  
    KCU.COLUMN_NAME,  
    TC.CONSTRAINT_NAME
FROM  
    INFORMATION_SCHEMA.TABLE_CONSTRAINTS AS TC
    JOIN INFORMATION_SCHEMA.KEY_COLUMN_USAGE AS KCU
    ON TC.CONSTRAINT_NAME = KCU.CONSTRAINT_NAME
WHERE  
    TC.CONSTRAINT_TYPE = 'UNIQUE'
    AND TC.TABLE_SCHEMA = 'coffeeshopdb';

-- CHECK check
SELECT
    TC.TABLE_NAME,  
    CC.CONSTRAINT_NAME,  
    CC.CHECK_CLAUSE
FROM  
    INFORMATION_SCHEMA.CHECK_CONSTRAINTS AS CC
    JOIN INFORMATION_SCHEMA.TABLE_CONSTRAINTS AS TC
    ON CC.CONSTRAINT_NAME = TC.CONSTRAINT_NAME
WHERE  
    CC.CONSTRAINT_SCHEMA = 'coffeeshopdb';

-- DEFAULT check
SELECT  
    TABLE_NAME,  
    COLUMN_NAME,  
    COLUMN_DEFAULT
FROM  
    INFORMATION_SCHEMA.COLUMNS
WHERE  
    COLUMN_DEFAULT IS NOT NULL
    AND TABLE_SCHEMA = 'coffeeshopdb';

-- Final SELECTs
SELECT * FROM Customer;
SELECT * FROM Category;
SELECT * FROM Coffee;
SELECT * FROM OrderTable;
SELECT * FROM OrderDetail;
