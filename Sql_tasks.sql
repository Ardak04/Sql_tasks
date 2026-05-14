CREATE DATABASE Customer_transactions;
USE Customer_transactions;

DROP TABLE IF EXISTS clients;

CREATE TABLE clients (
    Id_client INT PRIMARY KEY,
    Total_amount DECIMAL(12,2),
    Gender VARCHAR(10),
    Age INT,
    Count_city INT,
    Response_communcation VARCHAR(20),
    Communication_3month INT,
    Tenure INT
);

CREATE TABLE transactions (
    date_new DATE,
    Id_check INT,
    ID_client INT,
    Count_products INT,
    Sum_payment DECIMAL(12,2)
);

SET GLOBAL local_infile = 1;

LOAD DATA LOCAL INFILE 'C:/Users/еврика/Desktop/TRANSACTIONS-final(1).csv'
INTO TABLE transactions
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(date_new, Id_check, ID_client, Count_products, Sum_payment);

LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/TRANSACTIONS-final(1).csv'
INTO TABLE transactions
FIELDS TERMINATED BY ';'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(@date_new, Id_check, ID_client, Count_products, Sum_payment)
SET date_new = STR_TO_DATE(@date_new, '%d.%m.%Y');

SELECT*FROM transactions;


SHOW VARIABLES LIKE 'secure_file_priv';

SELECT * FROM clients;

WITH monthly_tx AS (
    SELECT 
        ID_client,
        DATE_FORMAT(date_new, '%Y-%m') AS ym,
        COUNT(*) AS cnt,
        SUM(Sum_payment) AS amt
    FROM transactions
    WHERE date_new BETWEEN '2015-06-01' AND '2016-06-01'
    GROUP BY ID_client, DATE_FORMAT(date_new, '%Y-%m')
),
continuous_clients AS (
    SELECT ID_client
    FROM monthly_tx
    GROUP BY ID_client
    HAVING COUNT(DISTINCT ym) = 12
)
SELECT 
    t.ID_client,
    ROUND(AVG(t.Sum_payment),2) AS avg_check,
    ROUND(SUM(t.Sum_payment)/12,2) AS avg_month_sum,
    COUNT(*) AS total_operations
FROM transactions t
JOIN continuous_clients c ON t.ID_client = c.ID_client
WHERE t.date_new BETWEEN '2015-06-01' AND '2016-06-01'
GROUP BY t.ID_client
ORDER BY t.ID_client;


SELECT 
    DATE_FORMAT(date_new,'%Y-%m') AS month_,
    ROUND(AVG(Sum_payment),2) AS avg_check_month,
    ROUND(COUNT(*) / COUNT(DISTINCT ID_client),2) AS avg_operations_month,
    COUNT(DISTINCT ID_client) AS clients_count,
    ROUND(COUNT(*) * 100.0 / (
        SELECT COUNT(*) 
        FROM transactions
        WHERE date_new BETWEEN '2015-06-01' AND '2016-06-01'
    ),2) AS percent_operations_year,
    ROUND(SUM(Sum_payment) * 100.0 / (
        SELECT SUM(Sum_payment)
        FROM transactions
        WHERE date_new BETWEEN '2015-06-01' AND '2016-06-01'
    ),2) AS percent_sum_year
FROM transactions
WHERE date_new BETWEEN '2015-06-01' AND '2016-06-01'
GROUP BY DATE_FORMAT(date_new,'%Y-%m')
ORDER BY month_;


SELECT 
    DATE_FORMAT(t.date_new,'%Y-%m') AS month_,
    COALESCE(c.Gender,'NA') AS gender_,
    ROUND(COUNT(DISTINCT t.ID_client) * 100.0 /
        SUM(COUNT(DISTINCT t.ID_client)) OVER(PARTITION BY DATE_FORMAT(t.date_new,'%Y-%m')),2
    ) AS percent_clients,
    ROUND(SUM(t.Sum_payment) * 100.0 /
        SUM(SUM(t.Sum_payment)) OVER(PARTITION BY DATE_FORMAT(t.date_new,'%Y-%m')),2
    ) AS percent_spend
FROM transactions t
LEFT JOIN clients c ON t.ID_client = c.Id_client
WHERE t.date_new BETWEEN '2015-06-01' AND '2016-06-01'
GROUP BY DATE_FORMAT(t.date_new,'%Y-%m'), COALESCE(c.Gender,'NA')
ORDER BY month_, gender_;


SELECT 
    CASE 
        WHEN c.Age IS NULL THEN 'NA'
        WHEN c.Age < 10 THEN '0-9'
        WHEN c.Age < 20 THEN '10-19'
        WHEN c.Age < 30 THEN '20-29'
        WHEN c.Age < 40 THEN '30-39'
        WHEN c.Age < 50 THEN '40-49'
        WHEN c.Age < 60 THEN '50-59'
        WHEN c.Age < 70 THEN '60-69'
        ELSE '70+'
    END AS age_group,
    COUNT(*) AS operations_count,
    ROUND(SUM(t.Sum_payment),2) AS total_sum,
    ROUND(AVG(t.Sum_payment),2) AS avg_check
FROM transactions t
LEFT JOIN clients c ON t.ID_client = c.Id_client
WHERE t.date_new BETWEEN '2015-06-01' AND '2016-06-01'
GROUP BY age_group
ORDER BY age_group;


SELECT 
    CONCAT(YEAR(t.date_new), '-Q', QUARTER(t.date_new)) AS quarter_,
    CASE 
        WHEN c.Age IS NULL THEN 'NA'
        WHEN c.Age < 10 THEN '0-9'
        WHEN c.Age < 20 THEN '10-19'
        WHEN c.Age < 30 THEN '20-29'
        WHEN c.Age < 40 THEN '30-39'
        WHEN c.Age < 50 THEN '40-49'
        WHEN c.Age < 60 THEN '50-59'
        WHEN c.Age < 70 THEN '60-69'
        ELSE '70+'
    END AS age_group,
    COUNT(*) AS operations_count,
    ROUND(AVG(t.Sum_payment),2) AS avg_check,
    ROUND(SUM(t.Sum_payment),2) AS total_sum,
    ROUND(SUM(t.Sum_payment) * 100.0 /
        SUM(SUM(t.Sum_payment)) OVER(PARTITION BY CONCAT(YEAR(t.date_new), '-Q', QUARTER(t.date_new))),2
    ) AS percent_sum_quarter
FROM transactions t
LEFT JOIN clients c ON t.ID_client = c.Id_client
WHERE t.date_new BETWEEN '2015-06-01' AND '2016-06-01'
GROUP BY quarter_, age_group
ORDER BY quarter_, age_group;


SELECT *
INTO OUTFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/result.csv'
FIELDS TERMINATED BY ';'
LINES TERMINATED BY '\n'
FROM transactions;