-- answers.sql
-- Q1: 1NF conversion (recommended JSON_TABLE method for MySQL 8+)

-- Backup
CREATE TABLE IF NOT EXISTS ProductDetail_backup AS SELECT * FROM ProductDetail;

-- Create normalized table
CREATE TABLE IF NOT EXISTS ProductDetail_1NF (
  OrderID INT,
  CustomerName VARCHAR(255),
  Product VARCHAR(255)
);

-- Insert using JSON_TABLE
INSERT INTO ProductDetail_1NF (OrderID, CustomerName, Product)
SELECT
  pd.OrderID,
  pd.CustomerName,
  jt.product
FROM ProductDetail AS pd
JOIN JSON_TABLE(
       CONCAT('[\"', REPLACE(pd.Products, ', ', '\",\"'), '\"]'),
       "$[*]" COLUMNS (product VARCHAR(255) PATH "$")
     ) AS jt;

-- Verification
SELECT * FROM ProductDetail_1NF ORDER BY OrderID;


-- Q2: Convert OrderDetails to 2NF

-- Backup
CREATE TABLE IF NOT EXISTS OrderDetails_backup AS SELECT * FROM OrderDetails;

-- Create Orders table
CREATE TABLE IF NOT EXISTS Orders_Normalized (
  OrderID INT PRIMARY KEY,
  CustomerName VARCHAR(255)
);

-- Create OrderItems table
CREATE TABLE IF NOT EXISTS OrderItems (
  OrderID INT,
  Product VARCHAR(255),
  Quantity INT,
  PRIMARY KEY (OrderID, Product),
  FOREIGN KEY (OrderID) REFERENCES Orders_Normalized(OrderID)
);

-- Populate Orders table (distinct orders)
INSERT INTO Orders_Normalized (OrderID, CustomerName)
SELECT DISTINCT OrderID, CustomerName
FROM OrderDetails;

-- Populate OrderItems table
INSERT INTO OrderItems (OrderID, Product, Quantity)
SELECT OrderID, Product, Quantity
FROM OrderDetails;

-- Verification
SELECT * FROM Orders_Normalized ORDER BY OrderID;
SELECT * FROM OrderItems ORDER BY OrderID, Product;
