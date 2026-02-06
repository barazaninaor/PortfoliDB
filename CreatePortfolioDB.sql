------------------------------------------------------------
-- 1) ENVIRONMENT CLEANUP
-- Delete the database if it already exists to start fresh.
------------------------------------------------------------
USE master;
GO

IF EXISTS (SELECT name
FROM sys.databases
WHERE name = N'PortfolioDB')
BEGIN
    -- Terminate all existing connections and roll back pending transactions
    ALTER DATABASE PortfolioDB SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE PortfolioDB;
END
GO

------------------------------------------------------------
-- 2) DATABASE INITIALIZATION
-- Create and switch to the new PortfolioDB.
------------------------------------------------------------
CREATE DATABASE PortfolioDB;
GO

USE PortfolioDB;
GO

------------------------------------------------------------
-- 3) SCHEMA DESIGN (Tables Creation)
-- Normalized structure consisting of 5 main tables.
------------------------------------------------------------

-- Storage for user profiles
CREATE TABLE Users
(
    user_id int IDENTITY(1,1) NOT NULL PRIMARY KEY,
    first_name varchar(100) NOT NULL,
    last_name varchar(100) NOT NULL,
    email varchar(100) UNIQUE NOT NULL,
    join_date DATE NOT NULL DEFAULT GETDATE()
);

-- Management of different investment portfolios per user
CREATE TABLE Portfolios
(
    portfolio_id int IDENTITY(1,1) NOT NULL PRIMARY KEY,
    portfolio_name varchar(100) NOT NULL,
    user_id int NOT NULL FOREIGN KEY REFERENCES Users(user_id)
);

-- Catalog of available stocks and financial instruments
CREATE TABLE Stocks
(
    stock_id int IDENTITY(1,1) NOT NULL PRIMARY KEY,
    ticker varchar(10) UNIQUE NOT NULL,
    company_name varchar(100) NOT NULL,
    sector varchar(50)
);

-- Ledger of all Buy/Sell activities (Source of truth for holdings)
CREATE TABLE Transactions
(
    transaction_id int IDENTITY(1,1) NOT NULL PRIMARY KEY,
    portfolio_id int NOT NULL FOREIGN KEY REFERENCES Portfolios(portfolio_id),
    stock_id int NOT NULL FOREIGN KEY REFERENCES Stocks(stock_id),
    transaction_type varchar(10) CHECK (transaction_type IN ('BUY', 'SELL')),
    quantity int NOT NULL,
    price_per_share DECIMAL(18,2) NOT NULL,
    transaction_date DATETIME NOT NULL DEFAULT GETDATE()
);

-- Tracking of live market valuations for Profit/Loss calculations
CREATE TABLE Market_Prices
(
    price_id int IDENTITY(1,1) NOT NULL PRIMARY KEY,
    stock_id int NOT NULL FOREIGN KEY REFERENCES Stocks(stock_id),
    current_price DECIMAL(18,2) NOT NULL,
    last_updated DATETIME DEFAULT GETDATE()
);
GO

------------------------------------------------------------
-- 4) DATA SEEDING
-- Populate tables with initial sample data.
------------------------------------------------------------

-- Inserting Sample Users
INSERT INTO Users
    (first_name, last_name, email)
VALUES
    ('Alex', 'Smith', 'alex@example.com'),
    ('Jordan', 'Cohen', 'jordan@example.com'),
    ('Taylor', 'Levi', 'taylor@example.com');

-- Inserting Market Assets
INSERT INTO Stocks
    (ticker, company_name, sector)
VALUES
    ('AAPL', 'Apple Inc.', 'Technology'),
    ('NVDA', 'Nvidia Corp.', 'Semiconductors'),
    ('MSFT', 'Microsoft Corp.', 'Software'),
    ('TSLA', 'Tesla Inc.', 'Automotive');

-- Defining User Portfolios
INSERT INTO Portfolios
    (portfolio_name, user_id)
VALUES
    ('Main Tech', 1),
    ('Retirement', 1),
    ('Risk Portfolio', 2),
    ('Dividend Growth', 3);

-- Recording Financial Transactions
INSERT INTO Transactions
    (portfolio_id, stock_id, transaction_type, quantity, price_per_share)
VALUES
    (1, 1, 'BUY', 10, 175.00),
    (1, 2, 'BUY', 2, 880.00),
    (3, 3, 'BUY', 15, 400.00),
    (3, 4, 'BUY', 50, 160.00),
    (2, 1, 'BUY', 5, 180.00);

-- Seeding Current Market Prices
INSERT INTO Market_Prices
    (stock_id, current_price)
VALUES
    (1, 192.50),
    -- Apple
    (2, 950.00),
    -- Nvidia
    (3, 420.15),
    -- Microsoft
    (4, 180.00); -- Tesla
GO