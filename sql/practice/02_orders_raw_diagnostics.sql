-- Учебная проверка пропусков и длины дат до преобразования.
USE olist_portfolio;

SELECT
    order_status,
    COUNT(*) AS orders_cnt,
    COUNT(*) - COUNT(NULLIF(order_delivered_customer_date, ''))
        AS missing_delivery_date_cnt
FROM orders_raw
GROUP BY order_status
ORDER BY orders_cnt DESC;

SELECT
    order_purchase_timestamp,
    CHAR_LENGTH(order_purchase_timestamp) AS value_length
FROM olist_portfolio.orders_raw
WHERE CHAR_LENGTH(order_purchase_timestamp) <> 19
   OR order_purchase_timestamp IS NULL
LIMIT 10;

SELECT
    order_id,
    order_approved_at,
    order_delivered_carrier_date,
    order_delivered_customer_date,
    order_estimated_delivery_date
FROM olist_portfolio.orders_raw
WHERE CHAR_LENGTH(NULLIF(order_approved_at, '')) <> 19
   OR CHAR_LENGTH(NULLIF(order_delivered_carrier_date, '')) <> 19
   OR CHAR_LENGTH(NULLIF(order_delivered_customer_date, '')) <> 19
   OR CHAR_LENGTH(order_estimated_delivery_date) <> 19
   OR order_estimated_delivery_date IS NULL
LIMIT 10;
