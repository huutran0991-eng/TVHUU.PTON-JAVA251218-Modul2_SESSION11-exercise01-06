CREATE DATABASE session11;
USE session11;
CREATE TABLE accounts (
account_id INT PRIMARY KEY,
customer_name VARCHAR(100),
balance DECIMAL(15,2) NOT NULL
);
INSERT INTO accounts (account_id, customer_name, balance)
VALUES (1, 'Nguyen Van A' , 500000),
(2, 'Tran Thi B', 2000000),
(3, 'Le Van C', 1500000),
(4, 'Pham Thi D', 8000000),
(5, 'Hoang Van E', 3000000),
(6, 'Vu Thi F', 4500000),
(7, 'Ngo Van G', 7000000),
(8, 'Do Thi H', 1200000),
(9, 'Dang Van I', 9000000),
(10, 'Bui Thi K', 2500000);

SELECT account_id, customer_name, balance
FROM accounts
WHERE account_id = 1;
START TRANSACTION;
UPDATE accounts
SET balance = balance + 1000000
WHERE account_id = 1;
COMMIT;
 


