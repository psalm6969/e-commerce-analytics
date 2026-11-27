-- Учебный пример ручного импорта двух CSV.
-- Содержит команды загрузки и диагностику ошибки преобразования дат.
-- Выполняйте отдельные блоки в учебной копии базы.

CREATE DATABASE IF NOT EXISTS olist_portfolio CHARACTER SET utf8mb4;

-- Импорт исходных строк заказов.
CREATE TABLE olist_portfolio.orders_raw (
    order_id TEXT,
    customer_id TEXT,
    order_status TEXT,
    order_purchase_timestamp TEXT,
    order_approved_at TEXT,
    order_delivered_carrier_date TEXT,
    order_delivered_customer_date TEXT,
    order_estimated_delivery_date TEXT
);

LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.4/Uploads/olist_orders_dataset.csv'
INTO TABLE olist_portfolio.orders_raw
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

USE olist_portfolio;

-- Типизация заказов.
CREATE TABLE orders (
    order_id VARCHAR(32) PRIMARY KEY NOT NULL UNIQUE,
    customer_id VARCHAR(32) NOT NULL,
    order_status VARCHAR(20) NOT NULL,
    order_purchase_timestamp DATETIME NOT NULL,
    order_approved_at DATETIME,
    order_delivered_carrier_date DATETIME,
    order_delivered_customer_date DATETIME,
    order_estimated_delivery_date DATE NOT NULL
);

INSERT INTO orders (
    order_id,
    customer_id,
    order_status,
    order_purchase_timestamp,
    order_approved_at,
    order_delivered_carrier_date,
    order_delivered_customer_date,
    order_estimated_delivery_date
)
SELECT
    order_id,
    customer_id,
    order_status,
    CAST(order_purchase_timestamp AS DATETIME),
    CASE WHEN order_approved_at = '' THEN NULL
         ELSE CAST(order_approved_at AS DATETIME) END,
    CASE WHEN order_delivered_carrier_date = '' THEN NULL
         ELSE CAST(order_delivered_carrier_date AS DATETIME) END,
    CASE WHEN order_delivered_customer_date = '' THEN NULL
         ELSE CAST(order_delivered_customer_date AS DATETIME) END,
    CAST(order_estimated_delivery_date AS DATE)
FROM olist_portfolio.orders_raw;

-- Диагностика предупреждения 1292 при преобразовании дат.
SELECT
    MIN(CAST(order_purchase_timestamp AS DATETIME)) AS purchase_at,
    MIN(CAST(NULLIF(order_approved_at, '') AS DATETIME)) AS approved_at,
    MIN(CAST(NULLIF(order_delivered_carrier_date, '') AS DATETIME)) AS carrier_at,
    MIN(CAST(NULLIF(order_delivered_customer_date, '') AS DATETIME)) AS delivered_at,
    MIN(CAST(order_estimated_delivery_date AS DATE)) AS estimated_date
FROM olist_portfolio.orders_raw;

WITH dates AS (
    SELECT order_id, 'purchase' AS field_name,
           order_purchase_timestamp AS raw_value
    FROM olist_portfolio.orders_raw

    UNION ALL
    SELECT order_id, 'approved', order_approved_at
    FROM olist_portfolio.orders_raw

    UNION ALL
    SELECT order_id, 'carrier', order_delivered_carrier_date
    FROM olist_portfolio.orders_raw

    UNION ALL
    SELECT order_id, 'delivered', order_delivered_customer_date
    FROM olist_portfolio.orders_raw

    UNION ALL
    SELECT order_id, 'estimated', order_estimated_delivery_date
    FROM olist_portfolio.orders_raw
)
SELECT
    order_id,
    field_name,
    QUOTE(raw_value) AS raw_value,
    CHAR_LENGTH(raw_value) AS value_length
FROM dates
WHERE NULLIF(raw_value, '') IS NOT NULL
  AND CASE
      WHEN field_name = 'estimated' THEN CAST(raw_value AS DATE) IS NULL
      ELSE CAST(raw_value AS DATETIME) IS NULL
  END
LIMIT 10;

SHOW WARNINGS;

SELECT
    COUNT(*) AS orders_cnt,
    COUNT(*) - COUNT(order_delivered_customer_date) AS missing_delivery_dates
FROM olist_portfolio.orders;

-- Импорт покупателей и сверка числа строк.
SELECT
    (SELECT COUNT(*) FROM olist_portfolio.customers_raw) AS raw_rows,
    (SELECT COUNT(*) FROM olist_portfolio.customers) AS customers_rows;

LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.4/Uploads/olist_customers_dataset.csv'
INTO TABLE olist_portfolio.customers_raw
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

INSERT INTO olist_portfolio.customers (
    customer_id,
    customer_unique_id,
    customer_zip_code_prefix,
    customer_city,
    customer_state
)
SELECT
    customer_id,
    customer_unique_id,
    customer_zip_code_prefix,
    customer_city,
    customer_state
FROM olist_portfolio.customers_raw;

SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT customer_id) AS unique_customer_ids,
    COUNT(DISTINCT customer_unique_id) AS unique_buyers
FROM olist_portfolio.customers;
