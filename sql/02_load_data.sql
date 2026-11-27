-- Загрузка девяти CSV Olist в MySQL 8.4.
-- Перед запуском выполните 01_create_schema.sql и скопируйте CSV в папку Uploads.
-- Выполняйте скрипт целиком в одном подключении. Заполненные таблицы пропускаются.
-- В итоговой проверке для каждой таблицы ожидается статус OK.

USE olist_portfolio;

SET @load_lock = IF(
    IS_USED_LOCK('olist_portfolio.load_csv') = CONNECTION_ID(),
    1,
    GET_LOCK('olist_portfolio.load_csv', 10)
);
DROP TEMPORARY TABLE IF EXISTS olist_csv_import;

-- customers
CREATE TEMPORARY TABLE olist_csv_import LIKE customers_raw;
LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.4/Uploads/olist_customers_dataset.csv'
INTO TABLE olist_csv_import
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY ''
LINES TERMINATED BY '\n'
IGNORE 1 LINES;
GET DIAGNOSTICS @load_conditions = NUMBER;
SELECT COUNT(*) INTO @csv_rows FROM olist_csv_import;
SELECT COUNT(*) INTO @raw_rows FROM customers_raw;

INSERT INTO customers_raw (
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
FROM olist_csv_import
WHERE @load_lock = 1
  AND @load_conditions = 0
  AND @csv_rows = 99441
  AND @raw_rows = 0;

SELECT COUNT(*) INTO @raw_rows FROM customers_raw;
SELECT COUNT(*) INTO @typed_rows FROM customers;
INSERT INTO customers (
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
FROM customers_raw
WHERE @load_lock = 1
  AND @raw_rows = 99441
  AND @typed_rows = 0;

DROP TEMPORARY TABLE olist_csv_import;

-- sellers
CREATE TEMPORARY TABLE olist_csv_import LIKE sellers_raw;
LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.4/Uploads/olist_sellers_dataset.csv'
INTO TABLE olist_csv_import
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY ''
LINES TERMINATED BY '\n'
IGNORE 1 LINES;
GET DIAGNOSTICS @load_conditions = NUMBER;
SELECT COUNT(*) INTO @csv_rows FROM olist_csv_import;
SELECT COUNT(*) INTO @raw_rows FROM sellers_raw;

INSERT INTO sellers_raw (
    seller_id,
    seller_zip_code_prefix,
    seller_city,
    seller_state
)
SELECT
    seller_id,
    seller_zip_code_prefix,
    seller_city,
    seller_state
FROM olist_csv_import
WHERE @load_lock = 1
  AND @load_conditions = 0
  AND @csv_rows = 3095
  AND @raw_rows = 0;

SELECT COUNT(*) INTO @raw_rows FROM sellers_raw;
SELECT COUNT(*) INTO @typed_rows FROM sellers;
INSERT INTO sellers (
    seller_id,
    seller_zip_code_prefix,
    seller_city,
    seller_state
)
SELECT
    seller_id,
    seller_zip_code_prefix,
    seller_city,
    seller_state
FROM sellers_raw
WHERE @load_lock = 1
  AND @raw_rows = 3095
  AND @typed_rows = 0;

DROP TEMPORARY TABLE olist_csv_import;

-- product_category_name_translation
CREATE TEMPORARY TABLE olist_csv_import LIKE product_category_name_translation_raw;
LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.4/Uploads/product_category_name_translation.csv'
INTO TABLE olist_csv_import
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY ''
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES;
GET DIAGNOSTICS @load_conditions = NUMBER;
SELECT COUNT(*) INTO @csv_rows FROM olist_csv_import;
SELECT COUNT(*) INTO @raw_rows FROM product_category_name_translation_raw;

INSERT INTO product_category_name_translation_raw (
    product_category_name,
    product_category_name_english
)
SELECT
    product_category_name,
    product_category_name_english
FROM olist_csv_import
WHERE @load_lock = 1
  AND @load_conditions = 0
  AND @csv_rows = 71
  AND @raw_rows = 0;

SELECT COUNT(*) INTO @raw_rows FROM product_category_name_translation_raw;
SELECT COUNT(*) INTO @typed_rows FROM product_category_name_translation;
INSERT INTO product_category_name_translation (
    product_category_name,
    product_category_name_english
)
SELECT
    product_category_name,
    product_category_name_english
FROM product_category_name_translation_raw
WHERE @load_lock = 1
  AND @raw_rows = 71
  AND @typed_rows = 0;

DROP TEMPORARY TABLE olist_csv_import;

-- products
CREATE TEMPORARY TABLE olist_csv_import LIKE products_raw;
LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.4/Uploads/olist_products_dataset.csv'
INTO TABLE olist_csv_import
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY ''
LINES TERMINATED BY '\n'
IGNORE 1 LINES;
GET DIAGNOSTICS @load_conditions = NUMBER;
SELECT COUNT(*) INTO @csv_rows FROM olist_csv_import;
SELECT COUNT(*) INTO @raw_rows FROM products_raw;

INSERT INTO products_raw (
    product_id,
    product_category_name,
    product_name_lenght,
    product_description_lenght,
    product_photos_qty,
    product_weight_g,
    product_length_cm,
    product_height_cm,
    product_width_cm
)
SELECT
    product_id,
    product_category_name,
    product_name_lenght,
    product_description_lenght,
    product_photos_qty,
    product_weight_g,
    product_length_cm,
    product_height_cm,
    product_width_cm
FROM olist_csv_import
WHERE @load_lock = 1
  AND @load_conditions = 0
  AND @csv_rows = 32951
  AND @raw_rows = 0;

SELECT COUNT(*) INTO @raw_rows FROM products_raw;
SELECT COUNT(*) INTO @typed_rows FROM products;
INSERT INTO products (
    product_id,
    product_category_name,
    product_name_length,
    product_description_length,
    product_photos_qty,
    product_weight_g,
    product_length_cm,
    product_height_cm,
    product_width_cm
)
SELECT
    product_id,
    NULLIF(product_category_name, ''),
    CAST(NULLIF(product_name_lenght, '') AS UNSIGNED),
    CAST(NULLIF(product_description_lenght, '') AS UNSIGNED),
    CAST(NULLIF(product_photos_qty, '') AS UNSIGNED),
    CAST(NULLIF(product_weight_g, '') AS UNSIGNED),
    CAST(NULLIF(product_length_cm, '') AS UNSIGNED),
    CAST(NULLIF(product_height_cm, '') AS UNSIGNED),
    CAST(NULLIF(product_width_cm, '') AS UNSIGNED)
FROM products_raw
WHERE @load_lock = 1
  AND @raw_rows = 32951
  AND @typed_rows = 0;

DROP TEMPORARY TABLE olist_csv_import;

-- orders
CREATE TEMPORARY TABLE olist_csv_import LIKE orders_raw;
LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.4/Uploads/olist_orders_dataset.csv'
INTO TABLE olist_csv_import
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY ''
LINES TERMINATED BY '\n'
IGNORE 1 LINES;
GET DIAGNOSTICS @load_conditions = NUMBER;
SELECT COUNT(*) INTO @csv_rows FROM olist_csv_import;
SELECT COUNT(*) INTO @raw_rows FROM orders_raw;

INSERT INTO orders_raw (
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
    order_purchase_timestamp,
    order_approved_at,
    order_delivered_carrier_date,
    order_delivered_customer_date,
    order_estimated_delivery_date
FROM olist_csv_import
WHERE @load_lock = 1
  AND @load_conditions = 0
  AND @csv_rows = 99441
  AND @raw_rows = 0;

SELECT COUNT(*) INTO @raw_rows FROM orders_raw;
SELECT COUNT(*) INTO @typed_rows FROM orders;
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
    CASE WHEN order_approved_at = '' THEN NULL ELSE CAST(order_approved_at AS DATETIME) END,
    CASE WHEN order_delivered_carrier_date = '' THEN NULL ELSE CAST(order_delivered_carrier_date AS DATETIME) END,
    CASE WHEN order_delivered_customer_date = '' THEN NULL ELSE CAST(order_delivered_customer_date AS DATETIME) END,
    CAST(order_estimated_delivery_date AS DATE)
FROM orders_raw
WHERE @load_lock = 1
  AND @raw_rows = 99441
  AND @typed_rows = 0;

DROP TEMPORARY TABLE olist_csv_import;

-- order_items
CREATE TEMPORARY TABLE olist_csv_import LIKE order_items_raw;
LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.4/Uploads/olist_order_items_dataset.csv'
INTO TABLE olist_csv_import
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY ''
LINES TERMINATED BY '\n'
IGNORE 1 LINES;
GET DIAGNOSTICS @load_conditions = NUMBER;
SELECT COUNT(*) INTO @csv_rows FROM olist_csv_import;
SELECT COUNT(*) INTO @raw_rows FROM order_items_raw;

INSERT INTO order_items_raw (
    order_id,
    order_item_id,
    product_id,
    seller_id,
    shipping_limit_date,
    price,
    freight_value
)
SELECT
    order_id,
    order_item_id,
    product_id,
    seller_id,
    shipping_limit_date,
    price,
    freight_value
FROM olist_csv_import
WHERE @load_lock = 1
  AND @load_conditions = 0
  AND @csv_rows = 112650
  AND @raw_rows = 0;

SELECT COUNT(*) INTO @raw_rows FROM order_items_raw;
SELECT COUNT(*) INTO @typed_rows FROM order_items;
INSERT INTO order_items (
    order_id,
    order_item_id,
    product_id,
    seller_id,
    shipping_limit_date,
    price,
    freight_value
)
SELECT
    order_id,
    CAST(order_item_id AS UNSIGNED),
    product_id,
    seller_id,
    CAST(shipping_limit_date AS DATETIME),
    CAST(price AS DECIMAL(12,2)),
    CAST(freight_value AS DECIMAL(12,2))
FROM order_items_raw
WHERE @load_lock = 1
  AND @raw_rows = 112650
  AND @typed_rows = 0;

DROP TEMPORARY TABLE olist_csv_import;

-- order_payments
CREATE TEMPORARY TABLE olist_csv_import LIKE order_payments_raw;
LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.4/Uploads/olist_order_payments_dataset.csv'
INTO TABLE olist_csv_import
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY ''
LINES TERMINATED BY '\n'
IGNORE 1 LINES;
GET DIAGNOSTICS @load_conditions = NUMBER;
SELECT COUNT(*) INTO @csv_rows FROM olist_csv_import;
SELECT COUNT(*) INTO @raw_rows FROM order_payments_raw;

INSERT INTO order_payments_raw (
    order_id,
    payment_sequential,
    payment_type,
    payment_installments,
    payment_value
)
SELECT
    order_id,
    payment_sequential,
    payment_type,
    payment_installments,
    payment_value
FROM olist_csv_import
WHERE @load_lock = 1
  AND @load_conditions = 0
  AND @csv_rows = 103886
  AND @raw_rows = 0;

SELECT COUNT(*) INTO @raw_rows FROM order_payments_raw;
SELECT COUNT(*) INTO @typed_rows FROM order_payments;
INSERT INTO order_payments (
    order_id,
    payment_sequential,
    payment_type,
    payment_installments,
    payment_value
)
SELECT
    order_id,
    CAST(payment_sequential AS UNSIGNED),
    payment_type,
    CAST(payment_installments AS UNSIGNED),
    CAST(payment_value AS DECIMAL(12,2))
FROM order_payments_raw
WHERE @load_lock = 1
  AND @raw_rows = 103886
  AND @typed_rows = 0;

DROP TEMPORARY TABLE olist_csv_import;

-- order_reviews
CREATE TEMPORARY TABLE olist_csv_import LIKE order_reviews_raw;
LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.4/Uploads/olist_order_reviews_dataset.csv'
INTO TABLE olist_csv_import
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY ''
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES;
GET DIAGNOSTICS @load_conditions = NUMBER;
SELECT COUNT(*) INTO @csv_rows FROM olist_csv_import;
SELECT COUNT(*) INTO @raw_rows FROM order_reviews_raw;

INSERT INTO order_reviews_raw (
    review_id,
    order_id,
    review_score,
    review_comment_title,
    review_comment_message,
    review_creation_date,
    review_answer_timestamp
)
SELECT
    review_id,
    order_id,
    review_score,
    review_comment_title,
    review_comment_message,
    review_creation_date,
    review_answer_timestamp
FROM olist_csv_import
WHERE @load_lock = 1
  AND @load_conditions = 0
  AND @csv_rows = 99224
  AND @raw_rows = 0;

SELECT COUNT(*) INTO @raw_rows FROM order_reviews_raw;
SELECT COUNT(*) INTO @typed_rows FROM order_reviews;
INSERT INTO order_reviews (
    review_id,
    order_id,
    review_score,
    review_comment_title,
    review_comment_message,
    review_creation_date,
    review_answer_timestamp
)
SELECT
    review_id,
    order_id,
    CAST(review_score AS UNSIGNED),
    NULLIF(review_comment_title, ''),
    NULLIF(review_comment_message, ''),
    CAST(review_creation_date AS DATETIME),
    CAST(review_answer_timestamp AS DATETIME)
FROM order_reviews_raw
WHERE @load_lock = 1
  AND @raw_rows = 99224
  AND @typed_rows = 0;

DROP TEMPORARY TABLE olist_csv_import;

-- geolocation
CREATE TEMPORARY TABLE olist_csv_import LIKE geolocation_raw;
LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.4/Uploads/olist_geolocation_dataset.csv'
INTO TABLE olist_csv_import
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY ''
LINES TERMINATED BY '\n'
IGNORE 1 LINES;
GET DIAGNOSTICS @load_conditions = NUMBER;
SELECT COUNT(*) INTO @csv_rows FROM olist_csv_import;
SELECT COUNT(*) INTO @raw_rows FROM geolocation_raw;

INSERT INTO geolocation_raw (
    geolocation_zip_code_prefix,
    geolocation_lat,
    geolocation_lng,
    geolocation_city,
    geolocation_state
)
SELECT
    geolocation_zip_code_prefix,
    geolocation_lat,
    geolocation_lng,
    geolocation_city,
    geolocation_state
FROM olist_csv_import
WHERE @load_lock = 1
  AND @load_conditions = 0
  AND @csv_rows = 1000163
  AND @raw_rows = 0;

SELECT COUNT(*) INTO @raw_rows FROM geolocation_raw;
SELECT COUNT(*) INTO @typed_rows FROM geolocation;
INSERT INTO geolocation (
    geolocation_zip_code_prefix,
    geolocation_lat,
    geolocation_lng,
    geolocation_city,
    geolocation_state
)
SELECT
    geolocation_zip_code_prefix,
    CAST(geolocation_lat AS DOUBLE),
    CAST(geolocation_lng AS DOUBLE),
    geolocation_city,
    geolocation_state
FROM geolocation_raw
WHERE @load_lock = 1
  AND @raw_rows = 1000163
  AND @typed_rows = 0;

DROP TEMPORARY TABLE olist_csv_import;

SELECT IF(@load_lock = 1, RELEASE_LOCK('olist_portfolio.load_csv'), NULL) AS lock_released;

-- Сверка с количеством записей в файлах.
WITH imported AS (
    SELECT 'customers' AS table_name, 99441 AS expected_rows,
           (SELECT COUNT(*) FROM customers_raw) AS raw_rows,
           (SELECT COUNT(*) FROM customers) AS typed_rows
    UNION ALL
    SELECT 'sellers' AS table_name, 3095 AS expected_rows,
           (SELECT COUNT(*) FROM sellers_raw) AS raw_rows,
           (SELECT COUNT(*) FROM sellers) AS typed_rows
    UNION ALL
    SELECT 'product_category_name_translation' AS table_name, 71 AS expected_rows,
           (SELECT COUNT(*) FROM product_category_name_translation_raw) AS raw_rows,
           (SELECT COUNT(*) FROM product_category_name_translation) AS typed_rows
    UNION ALL
    SELECT 'products' AS table_name, 32951 AS expected_rows,
           (SELECT COUNT(*) FROM products_raw) AS raw_rows,
           (SELECT COUNT(*) FROM products) AS typed_rows
    UNION ALL
    SELECT 'orders' AS table_name, 99441 AS expected_rows,
           (SELECT COUNT(*) FROM orders_raw) AS raw_rows,
           (SELECT COUNT(*) FROM orders) AS typed_rows
    UNION ALL
    SELECT 'order_items' AS table_name, 112650 AS expected_rows,
           (SELECT COUNT(*) FROM order_items_raw) AS raw_rows,
           (SELECT COUNT(*) FROM order_items) AS typed_rows
    UNION ALL
    SELECT 'order_payments' AS table_name, 103886 AS expected_rows,
           (SELECT COUNT(*) FROM order_payments_raw) AS raw_rows,
           (SELECT COUNT(*) FROM order_payments) AS typed_rows
    UNION ALL
    SELECT 'order_reviews' AS table_name, 99224 AS expected_rows,
           (SELECT COUNT(*) FROM order_reviews_raw) AS raw_rows,
           (SELECT COUNT(*) FROM order_reviews) AS typed_rows
    UNION ALL
    SELECT 'geolocation' AS table_name, 1000163 AS expected_rows,
           (SELECT COUNT(*) FROM geolocation_raw) AS raw_rows,
           (SELECT COUNT(*) FROM geolocation) AS typed_rows
)
SELECT table_name, expected_rows, raw_rows, typed_rows,
       CASE WHEN raw_rows = expected_rows AND typed_rows = expected_rows
            THEN 'OK' ELSE 'CHECK' END AS status
FROM imported
ORDER BY table_name;
