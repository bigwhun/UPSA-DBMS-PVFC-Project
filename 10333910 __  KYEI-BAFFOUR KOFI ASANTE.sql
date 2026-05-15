-- 1. Setup Database
CREATE DATABASE IF NOT EXISTS PineValleyFC;
USE PineValleyFC;

-- 2. Clean up existing tables to avoid "Table already exists" errors
-- We drop them in reverse order of creation because of Foreign Key dependencies
SET FOREIGN_KEY_CHECKS = 0; 
DROP TABLE IF EXISTS OrderLine_T;
DROP TABLE IF EXISTS Order_T;
DROP TABLE IF EXISTS Product_T;
DROP TABLE IF EXISTS Customer_T;
SET FOREIGN_KEY_CHECKS = 1;

-- 3. Create tables
CREATE TABLE Customer_T (
    CustomerID INT PRIMARY KEY,
    CustomerName VARCHAR(50) NOT NULL,
    CustomerCity VARCHAR(50),
    CustomerState VARCHAR(30)
);

CREATE TABLE Product_T (
    ProductID INT PRIMARY KEY,
    ProductDescription VARCHAR(100),
    ProductFinish VARCHAR(30),
    ProductStandardPrice DECIMAL(10,2),
    CONSTRAINT chk_finish CHECK (ProductFinish IN ('Natural Ash', 'Red Oak', 'Cherry'))
);

CREATE TABLE Order_T (
    OrderID INT PRIMARY KEY,
    OrderDate DATE,
    CustomerID INT,
    FOREIGN KEY (CustomerID) REFERENCES Customer_T(CustomerID)
);

CREATE TABLE OrderLine_T (
    OrderID INT,
    ProductID INT,
    OrderedQuantity INT,
    PRIMARY KEY (OrderID, ProductID),
    FOREIGN KEY (OrderID) REFERENCES Order_T(OrderID),
    FOREIGN KEY (ProductID) REFERENCES Product_T(ProductID)
);

-- 4. Alterations and Indexes
ALTER TABLE Customer_T ADD CustomerEmail VARCHAR(50);
CREATE INDEX idx_product_price ON Product_T(ProductStandardPrice); 

-- 5. Data Insertion
INSERT INTO Customer_T (CustomerID, CustomerName, CustomerCity, CustomerState, CustomerEmail) VALUES 
(1100, 'Prince Nana', 'Accra', 'Greater Accra', 'nana@gmail.com'),
(1101, 'Amina Razak', 'Kumasi', 'Ashanti', 'amina@gmail.com'),
(1102, 'Christ Annan', 'Tema', 'Greater Accra', 'annan@gmail.com'),
(1103, 'Esi Abena', 'Cape Coast', 'Central', 'esi@gmail.com'),
(1104, 'Kyei-Baffour Kofi Asante', 'Kumasi', 'Ashanti', 'asante@gmail.com');

INSERT INTO Product_T (ProductID, ProductDescription, ProductFinish, ProductStandardPrice) VALUES 
(101, 'Office Desk', 'Natural Ash', 350.00),
(102, 'Side Table', 'Red Oak', 120.00),
(103, 'Bookshelf', 'Cherry', 225.00),
(104, 'Lamp Stand', 'Natural Ash', 95.00),
(105, 'Coffee Table', 'Cherry', 500.00),
(106, 'Cherry Dining Table', 'Cherry', 800.00);

INSERT INTO Order_T (OrderID, OrderDate, CustomerID) VALUES 
(2001, '2024-01-15', 1100),
(2002, '2024-02-20', 1101),
(2003, '2024-03-10', 1102),
(2004, '2024-04-05', 1103),
(2005, '2024-05-12', 1104);

INSERT INTO OrderLine_T (OrderID, ProductID, OrderedQuantity) VALUES 
(2001, 101, 2),
(2001, 102, 4),
(2002, 103, 1),
(2003, 104, 3),
(2004, 105, 5);

-- 6. Queries & Updates
-- Filtering: Customers from 'Accra' or 'Kumasi'
SELECT CustomerName, CustomerCity, CustomerState
FROM Customer_T
WHERE CustomerCity IN ('Accra', 'Kumasi')
ORDER BY CustomerName ASC;

-- Aggregate Functions
SELECT 
    MAX(ProductStandardPrice) AS Max_Price,
    MIN(ProductStandardPrice) AS Min_Price,
    AVG(ProductStandardPrice) AS Avg_Price
FROM Product_T;

-- Inner Join
SELECT o.OrderID, c.CustomerName
FROM Order_T o
INNER JOIN Customer_T c ON o.CustomerID = c.CustomerID;

-- Update record
UPDATE Customer_T
SET CustomerCity = 'Koforidua'
WHERE CustomerID = 1100;

-- 7. Security (Permissions)
-- NOTE: These will fail if the user 'Sales_Clerk' doesn't exist on the server yet.
-- To fix, run: CREATE USER 'Sales_Clerk'@'localhost';
GRANT SELECT, INSERT ON Order_T TO Sales_Clerk;
REVOKE DELETE ON Product_T FROM Sales_Clerk;