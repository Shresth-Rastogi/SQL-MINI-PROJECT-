CREATE DATABASE BankDB;
USE BankDB;
CREATE TABLE Customers (
CustomerID INT PRIMARY KEY,
FirstName VARCHAR(50) NOT NULL,
LastName VARCHAR(50) NOT NULL,
DateOfBirth DATE,
Address VARCHAR(255),
PhoneNumber VARCHAR(15) UNIQUE,
Email VARCHAR(100) UNIQUE
);
CREATE TABLE Accounts (
AccountID INT PRIMARY KEY,
CustomerID INT NOT NULL,
AccountType VARCHAR(20) NOT NULL,
Balance DECIMAL(15,2) DEFAULT 0.00,
OpenDate DATE,
AccountStatus VARCHAR(10) DEFAULT 'Active',
FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID)
);
CREATE TABLE Transactions (
TransactionID INT PRIMARY KEY,
AccountID INT NOT NULL,
TransactionType VARCHAR(20) NOT NULL,
Amount DECIMAL(10,2) NOT NULL,
TransactionDate TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
FOREIGN KEY (AccountID) REFERENCES Accounts(AccountID)
);
INSERT INTO Customers VALUES
(101, 'Rohan', 'Sharma', '1985-06-15', 'Flat 401, Galaxy Heights, Pune', '9876543210',
'rohan.sharma@email.com'),
(102, 'Priya', 'Verma', '1992-11-20', 'Sector 15, Huda Road, Gurgaon', '9911223344',
'priya.verma@email.com'),
(103, 'Amit', 'Joshi', '1978-03-01', 'B-10, Green Park, New Delhi', '9753108642',
'amit.joshi@email.com'),
(104, 'Anjali', 'Singh', '2000-08-25', '12/A, Linking Road, Mumbai', '8800998877',
'anjali.singh@email.com'),
(105, 'Deepak', 'Kumar', '1965-01-10', 'Phase 3, Electronic City, Bangalore', '9000111222',
'deepak.kumar@email.com');
INSERT INTO Accounts VALUES
(5001, 101, 'Savings', 75500.50, '2020-01-10', 'Active'),
(5002, 102, 'Checking', 12340.75, '2021-05-20', 'Active'),
(5003, 103, 'Savings', 150000.00, '2015-08-01', 'Active'),
(5004, 104, 'Checking', 3500.20, '2023-11-05', 'Active'),
(5005, 101, 'Checking', 4500.00, '2022-03-15', 'Active'),
(5006, 102, 'Loan', 0.00, '2024-02-01', 'Active');
INSERT INTO Transactions VALUES
(1001, 5001, 'Deposit', 10000.00, '2025-10-01 10:30:00'),
(1002, 5001, 'Withdrawal', 2500.00, '2025-10-02 14:45:00'),
(1003, 5005, 'Deposit', 500.00, '2025-10-05 09:00:00'),
(1004, 5001, 'Transfer', 5000.00, '2025-10-05 11:20:00'),
(1005, 5002, 'Deposit', 2000.00, '2025-10-10 12:00:00'),
(1006, 5002, 'Withdrawal', 500.00, '2025-10-11 16:30:00'),
(1007, 5003, 'Deposit', 50000.00, '2024-03-20 08:00:00'),
(1008, 5004, 'Deposit', 1000.00, '2025-11-15 13:00:00'),
(1009, 5004, 'Transfer', 500.00, '2025-11-16 11:00:00'),
(1010, 5001, 'Deposit', 1500.00, '2025-11-18 10:15:00'),
(1011, 5002, 'Withdrawal', 1000.00, '2025-11-19 09:30:00'),
(1012, 5005, 'Transfer', 100.00, '2025-11-20 17:00:00');
CREATE VIEW CustomerAccountSummary AS
SELECT
C.CustomerID,
C.FirstName,
C.LastName,
A.AccountID,
A.AccountType,
A.Balance,
A.OpenDate
FROM Customers C
JOIN Accounts A ON C.CustomerID = A.CustomerID;
CREATE VIEW AccountTransactionAggregates AS
SELECT
A.AccountID,
SUM(CASE WHEN T.TransactionType = 'Deposit' THEN T.Amount ELSE 0 END) AS
TotalDeposited,
SUM(CASE WHEN T.TransactionType = 'Withdrawal' THEN T.Amount ELSE 0 END) AS
TotalWithdrawn,
COUNT(T.TransactionID) AS TotalTransactionCount
FROM Accounts A
LEFT JOIN Transactions T ON A.AccountID = T.AccountID
GROUP BY A.AccountID;
SELECT
C.FirstName,
C.LastName,
Agg.TotalDeposited,
Agg.TotalTransactionCount
FROM Customers C
JOIN Accounts A ON C.CustomerID = A.CustomerID
JOIN AccountTransactionAggregates Agg ON A.AccountID = Agg.AccountID
ORDER BY Agg.TotalDeposited DESC, Agg.TotalTransactionCount DESC
LIMIT 5;
SELECT
C.FirstName,
C.LastName,
A.AccountID,
A.Balance
FROM Accounts A
JOIN Customers C ON A.CustomerID = C.CustomerID
WHERE A.AccountStatus = 'Active'
AND A.AccountID NOT IN (
SELECT DISTINCT AccountID
FROM Transactions
WHERE TransactionDate >= DATE_SUB(CURDATE(), INTERVAL 6 MONTH)
);
SELECT
DATE_FORMAT(OpenDate, '%Y-%m') AS OpenMonth,
AccountType,
COUNT(AccountID) AS NewAccountsCount
FROM Accounts
GROUP BY OpenMonth, AccountType
ORDER BY OpenMonth, AccountType;
SELECT
FirstName,
LastName,
Balance,
CASE
WHEN Balance > (SELECT AVG(Balance) FROM Accounts)
THEN 'Above Average Balance'
ELSE 'Below Average Balance'
END AS BalanceSegment
FROM CustomerAccountSummary
ORDER BY Balance DESC;
SELECT AccountID, Balance,
Balance * 1.05 AS BalanceAfterInterest
FROM Accounts
WHERE AccountType = 'Savings';
SELECT A.AccountID, C.FirstName, C.LastName
FROM Accounts A
JOIN Customers C ON A.CustomerID = C.CustomerID
LEFT JOIN Transactions T ON A.AccountID = T.AccountID
WHERE T.TransactionID IS NULL;
