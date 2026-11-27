-- Схема Olist для MySQL 8.4.
-- Внешние ключи проверены по исходным CSV Olist.

CREATE DATABASE IF NOT EXISTS olist_portfolio CHARACTER SET utf8mb4;

-- Исходные CSV. Порядок столбцов совпадает с заголовками.
CREATE TABLE IF NOT EXISTS olist_portfolio.customers_raw (
    customer_id TEXT,
    customer_unique_id TEXT,
    customer_zip_code_prefix TEXT,
    customer_city TEXT,
    customer_state TEXT
) ENGINE=InnoDB
 DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS olist_portfolio.sellers_raw (
    seller_id TEXT,
    seller_zip_code_prefix TEXT,
    seller_city TEXT,
    seller_state TEXT
) ENGINE=InnoDB
 DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS olist_portfolio.product_category_name_translation_raw (
    product_category_name TEXT,
    product_category_name_english TEXT
) ENGINE=InnoDB
 DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS olist_portfolio.products_raw (
    product_id TEXT,
    product_category_name TEXT,
    product_name_lenght TEXT,
    product_description_lenght TEXT,
    product_photos_qty TEXT,
    product_weight_g TEXT,
    product_length_cm TEXT,
    product_height_cm TEXT,
    product_width_cm TEXT
) ENGINE=InnoDB
 DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS olist_portfolio.orders_raw (
    order_id TEXT,
    customer_id TEXT,
    order_status TEXT,
    order_purchase_timestamp TEXT,
    order_approved_at TEXT,
    order_delivered_carrier_date TEXT,
    order_delivered_customer_date TEXT,
    order_estimated_delivery_date TEXT
) ENGINE=InnoDB
 DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS olist_portfolio.order_items_raw (
    order_id TEXT,
    order_item_id TEXT,
    product_id TEXT,
    seller_id TEXT,
    shipping_limit_date TEXT,
    price TEXT,
    freight_value TEXT
) ENGINE=InnoDB
 DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS olist_portfolio.order_payments_raw (
    order_id TEXT,
    payment_sequential TEXT,
    payment_type TEXT,
    payment_installments TEXT,
    payment_value TEXT
) ENGINE=InnoDB
 DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS olist_portfolio.order_reviews_raw (
    review_id TEXT,
    order_id TEXT,
    review_score TEXT,
    review_comment_title TEXT,
    review_comment_message TEXT,
    review_creation_date TEXT,
    review_answer_timestamp TEXT
) ENGINE=InnoDB
 DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS olist_portfolio.geolocation_raw (
    geolocation_zip_code_prefix TEXT,
    geolocation_lat TEXT,
    geolocation_lng TEXT,
    geolocation_city TEXT,
    geolocation_state TEXT
) ENGINE=InnoDB
 DEFAULT CHARSET=utf8mb4;

-- Таблицы с типами для анализа.
CREATE TABLE IF NOT EXISTS olist_portfolio.customers (
    customer_id VARCHAR(32) NOT NULL,
    customer_unique_id VARCHAR(32) NOT NULL,
    customer_zip_code_prefix CHAR(5) NOT NULL,
    customer_city VARCHAR(100) NOT NULL,
    customer_state CHAR(2) NOT NULL,
    PRIMARY KEY (customer_id)
) ENGINE=InnoDB
 DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS olist_portfolio.sellers (
    seller_id VARCHAR(32) NOT NULL,
    seller_zip_code_prefix CHAR(5) NOT NULL,
    seller_city VARCHAR(100) NOT NULL,
    seller_state CHAR(2) NOT NULL,
    PRIMARY KEY (seller_id)
) ENGINE=InnoDB
 DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS olist_portfolio.product_category_name_translation (
    product_category_name VARCHAR(64) NOT NULL,
    product_category_name_english VARCHAR(64) NOT NULL,
    PRIMARY KEY (product_category_name)
) ENGINE=InnoDB
 DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS olist_portfolio.products (
    product_id VARCHAR(32) NOT NULL,
    product_category_name VARCHAR(64) NULL,
    product_name_length SMALLINT UNSIGNED NULL,
    product_description_length SMALLINT UNSIGNED NULL,
    product_photos_qty SMALLINT UNSIGNED NULL,
    product_weight_g INT UNSIGNED NULL,
    product_length_cm SMALLINT UNSIGNED NULL,
    product_height_cm SMALLINT UNSIGNED NULL,
    product_width_cm SMALLINT UNSIGNED NULL,
    PRIMARY KEY (product_id)
) ENGINE=InnoDB
 DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS olist_portfolio.orders (
    order_id VARCHAR(32) NOT NULL,
    customer_id VARCHAR(32) NOT NULL,
    order_status VARCHAR(20) NOT NULL,
    order_purchase_timestamp DATETIME NOT NULL,
    order_approved_at DATETIME NULL,
    order_delivered_carrier_date DATETIME NULL,
    order_delivered_customer_date DATETIME NULL,
    order_estimated_delivery_date DATE NOT NULL,
    PRIMARY KEY (order_id)
) ENGINE=InnoDB
 DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS olist_portfolio.order_items (
    order_id VARCHAR(32) NOT NULL,
    order_item_id SMALLINT UNSIGNED NOT NULL,
    product_id VARCHAR(32) NOT NULL,
    seller_id VARCHAR(32) NOT NULL,
    shipping_limit_date DATETIME NOT NULL,
    price DECIMAL(12,2) NOT NULL,
    freight_value DECIMAL(12,2) NOT NULL,
    PRIMARY KEY (order_id, order_item_id)
) ENGINE=InnoDB
 DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS olist_portfolio.order_payments (
    order_id VARCHAR(32) NOT NULL,
    payment_sequential SMALLINT UNSIGNED NOT NULL,
    payment_type VARCHAR(32) NOT NULL,
    payment_installments SMALLINT UNSIGNED NOT NULL,
    payment_value DECIMAL(12,2) NOT NULL,
    PRIMARY KEY (order_id, payment_sequential)
) ENGINE=InnoDB
 DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS olist_portfolio.order_reviews (
    review_id VARCHAR(32) NOT NULL,
    order_id VARCHAR(32) NOT NULL,
    review_score TINYINT UNSIGNED NOT NULL,
    review_comment_title TEXT NULL,
    review_comment_message TEXT NULL,
    review_creation_date DATETIME NOT NULL,
    review_answer_timestamp DATETIME NOT NULL,
    PRIMARY KEY (review_id, order_id)
) ENGINE=InnoDB
 DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS olist_portfolio.geolocation (
    geolocation_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    geolocation_zip_code_prefix CHAR(5) NOT NULL,
    geolocation_lat DOUBLE NOT NULL,
    geolocation_lng DOUBLE NOT NULL,
    geolocation_city VARCHAR(100) NOT NULL,
    geolocation_state CHAR(2) NOT NULL,
    PRIMARY KEY (geolocation_id)
) ENGINE=InnoDB
 DEFAULT CHARSET=utf8mb4;

-- Внешние ключи добавляются после создания всех таблиц.
-- Проверка метаданных позволяет запускать скрипт и в существующей базе.
-- У двух категорий нет перевода. Почтовый префикс в geolocation повторяется.

SET @fk_statement = IF(
    EXISTS (
        SELECT 1
        FROM information_schema.key_column_usage
        WHERE constraint_schema = 'olist_portfolio'
          AND table_name = 'orders'
          AND column_name = 'customer_id'
          AND referenced_table_schema = 'olist_portfolio'
          AND referenced_table_name = 'customers'
          AND referenced_column_name = 'customer_id'
    ),
    'DO 0',
    'ALTER TABLE olist_portfolio.orders
     ADD CONSTRAINT fk_orders_customer FOREIGN KEY (customer_id)
     REFERENCES olist_portfolio.customers (customer_id)'
);
PREPARE olist_fk FROM @fk_statement;
EXECUTE olist_fk;
DEALLOCATE PREPARE olist_fk;

SET @fk_statement = IF(
    EXISTS (
        SELECT 1
        FROM information_schema.key_column_usage
        WHERE constraint_schema = 'olist_portfolio'
          AND table_name = 'order_items'
          AND column_name = 'order_id'
          AND referenced_table_schema = 'olist_portfolio'
          AND referenced_table_name = 'orders'
          AND referenced_column_name = 'order_id'
    ),
    'DO 0',
    'ALTER TABLE olist_portfolio.order_items
     ADD CONSTRAINT fk_order_items_order FOREIGN KEY (order_id)
     REFERENCES olist_portfolio.orders (order_id)'
);
PREPARE olist_fk FROM @fk_statement;
EXECUTE olist_fk;
DEALLOCATE PREPARE olist_fk;

SET @fk_statement = IF(
    EXISTS (
        SELECT 1
        FROM information_schema.key_column_usage
        WHERE constraint_schema = 'olist_portfolio'
          AND table_name = 'order_items'
          AND column_name = 'product_id'
          AND referenced_table_schema = 'olist_portfolio'
          AND referenced_table_name = 'products'
          AND referenced_column_name = 'product_id'
    ),
    'DO 0',
    'ALTER TABLE olist_portfolio.order_items
     ADD CONSTRAINT fk_order_items_product FOREIGN KEY (product_id)
     REFERENCES olist_portfolio.products (product_id)'
);
PREPARE olist_fk FROM @fk_statement;
EXECUTE olist_fk;
DEALLOCATE PREPARE olist_fk;

SET @fk_statement = IF(
    EXISTS (
        SELECT 1
        FROM information_schema.key_column_usage
        WHERE constraint_schema = 'olist_portfolio'
          AND table_name = 'order_items'
          AND column_name = 'seller_id'
          AND referenced_table_schema = 'olist_portfolio'
          AND referenced_table_name = 'sellers'
          AND referenced_column_name = 'seller_id'
    ),
    'DO 0',
    'ALTER TABLE olist_portfolio.order_items
     ADD CONSTRAINT fk_order_items_seller FOREIGN KEY (seller_id)
     REFERENCES olist_portfolio.sellers (seller_id)'
);
PREPARE olist_fk FROM @fk_statement;
EXECUTE olist_fk;
DEALLOCATE PREPARE olist_fk;

SET @fk_statement = IF(
    EXISTS (
        SELECT 1
        FROM information_schema.key_column_usage
        WHERE constraint_schema = 'olist_portfolio'
          AND table_name = 'order_payments'
          AND column_name = 'order_id'
          AND referenced_table_schema = 'olist_portfolio'
          AND referenced_table_name = 'orders'
          AND referenced_column_name = 'order_id'
    ),
    'DO 0',
    'ALTER TABLE olist_portfolio.order_payments
     ADD CONSTRAINT fk_order_payments_order FOREIGN KEY (order_id)
     REFERENCES olist_portfolio.orders (order_id)'
);
PREPARE olist_fk FROM @fk_statement;
EXECUTE olist_fk;
DEALLOCATE PREPARE olist_fk;

SET @fk_statement = IF(
    EXISTS (
        SELECT 1
        FROM information_schema.key_column_usage
        WHERE constraint_schema = 'olist_portfolio'
          AND table_name = 'order_reviews'
          AND column_name = 'order_id'
          AND referenced_table_schema = 'olist_portfolio'
          AND referenced_table_name = 'orders'
          AND referenced_column_name = 'order_id'
    ),
    'DO 0',
    'ALTER TABLE olist_portfolio.order_reviews
     ADD CONSTRAINT fk_order_reviews_order FOREIGN KEY (order_id)
     REFERENCES olist_portfolio.orders (order_id)'
);
PREPARE olist_fk FROM @fk_statement;
EXECUTE olist_fk;
DEALLOCATE PREPARE olist_fk;

-- Проверка наличия таблиц и числа строк в ранее загруженной orders.
SELECT
    COUNT(*) AS expected_tables_present,
    (SELECT COUNT(*) FROM olist_portfolio.orders) AS orders_rows
FROM information_schema.tables
WHERE table_schema = 'olist_portfolio'
  AND table_type = 'BASE TABLE'
  AND table_name IN (
      'customers_raw', 'sellers_raw', 'product_category_name_translation_raw',
      'products_raw', 'orders_raw', 'order_items_raw', 'order_payments_raw',
      'order_reviews_raw', 'geolocation_raw',
      'customers', 'sellers', 'product_category_name_translation',
      'products', 'orders', 'order_items', 'order_payments',
      'order_reviews', 'geolocation'
  );

-- Связи, зарегистрированные MySQL в этой схеме.
SELECT constraint_name, table_name, column_name,
       referenced_table_name, referenced_column_name
FROM information_schema.key_column_usage
WHERE constraint_schema = 'olist_portfolio'
  AND referenced_table_schema = 'olist_portfolio'
ORDER BY table_name, constraint_name, ordinal_position;
