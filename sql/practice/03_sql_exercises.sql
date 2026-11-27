-- Учебные запросы по заказам, покупателям и продажам.
USE olist_portfolio;

-- Проверка строк и ключей после загрузки.
SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT order_id) AS unique_order_ids
FROM olist_portfolio.orders_raw;

SELECT
    order_status,
    COUNT(*) AS orders_cnt,
    COUNT(*) - COUNT(NULLIF(order_delivered_customer_date, ''))
        AS missing_delivery_date_cnt
FROM orders_raw
GROUP BY order_status
ORDER BY orders_cnt DESC;

SELECT *
FROM orders_raw;

SELECT
    (SELECT COUNT(*) FROM olist_portfolio.customers_raw) AS raw_rows,
    (SELECT COUNT(*) FROM olist_portfolio.customers) AS customers_rows;

SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT customer_id) AS unique_customer_ids,
    COUNT(DISTINCT customer_unique_id) AS unique_buyers
FROM olist_portfolio.customers;

-- Связи заказов и покупателей.
SELECT COUNT(*) AS orders_without_customer
FROM orders AS o
LEFT JOIN customers AS c
    ON o.customer_id = c.customer_id
WHERE c.customer_id IS NULL;

SELECT
    customer_id,
    COUNT(*) AS orders_cnt
FROM orders
GROUP BY customer_id
HAVING COUNT(*) > 1;

SELECT
    c.customer_unique_id,
    COUNT(*) AS orders_cnt
FROM olist_portfolio.orders AS o
JOIN olist_portfolio.customers AS c
    ON o.customer_id = c.customer_id
GROUP BY c.customer_unique_id
HAVING COUNT(*) > 1;

-- Пропуски переводов, порядок событий доставки и ключи отзывов.
SELECT
    p.product_category_name,
    COUNT(*) AS products_cnt
FROM products AS p
LEFT JOIN product_category_name_translation AS pc
    ON p.product_category_name = pc.product_category_name
WHERE p.product_category_name IS NOT NULL
  AND pc.product_category_name IS NULL
GROUP BY p.product_category_name;

SELECT
    order_id,
    order_delivered_carrier_date,
    order_delivered_customer_date
FROM orders
WHERE order_delivered_carrier_date > order_delivered_customer_date;

SELECT
    review_id,
    COUNT(*) AS rvw_cnt
FROM order_reviews
GROUP BY review_id
HAVING COUNT(*) > 1;

SELECT order_id
FROM order_reviews
WHERE review_id = '00130cbe1f9d422698c812ed8ded1919';

-- Стоимость товаров и средний чек по месяцам покупки.
SELECT
    SUM(oi.price) AS total,
    COUNT(DISTINCT o.order_id) AS orders_cnt,
    ROUND(SUM(oi.price) / COUNT(DISTINCT o.order_id), 2) AS avg_total,
    DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS purchase_month
FROM orders AS o
INNER JOIN order_items AS oi
    ON oi.order_id = o.order_id
WHERE o.order_status = 'delivered'
GROUP BY purchase_month
ORDER BY purchase_month;

-- Динамика месяц к месяцу на непрерывном отрезке.
WITH monthly_sales AS (
    SELECT
        SUM(oi.price) AS total,
        COUNT(DISTINCT o.order_id) AS orders_cnt,
        ROUND(SUM(oi.price) / COUNT(DISTINCT o.order_id), 2) AS avg_total,
        DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS purchase_month
    FROM orders AS o
    INNER JOIN order_items AS oi
        ON oi.order_id = o.order_id
    WHERE o.order_status = 'delivered'
      AND o.order_purchase_timestamp >= '2017-02-01'
      AND o.order_purchase_timestamp < '2018-08-01'
    GROUP BY purchase_month
    ORDER BY purchase_month
),
monthly_with_previous AS (
    SELECT
        total,
        orders_cnt,
        avg_total,
        purchase_month,
        LAG(total) OVER (ORDER BY purchase_month) AS previous_month_total
    FROM monthly_sales
    ORDER BY purchase_month
)
SELECT
    purchase_month,
    total,
    orders_cnt,
    avg_total,
    previous_month_total,
    ROUND(
        100 * (total - previous_month_total) / NULLIF(previous_month_total, 0),
        2
    ) AS mom_pct
FROM monthly_with_previous
ORDER BY purchase_month;
