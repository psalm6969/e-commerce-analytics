-- Проверки качества Olist после загрузки CSV.
USE olist_portfolio;

-- Пропуски фактической даты доставки по статусам заказа.
SELECT
    order_status,
    COUNT(*) AS orders_cnt,
    COUNT(*) - COUNT(order_delivered_customer_date) AS missing_delivery_date_cnt
FROM orders
GROUP BY order_status
ORDER BY orders_cnt DESC;

-- Товары с указанной категорией, для которой отсутствует перевод.
SELECT
    p.product_category_name,
    COUNT(*) AS products_cnt
FROM products AS p
LEFT JOIN product_category_name_translation AS pc
    ON p.product_category_name = pc.product_category_name
WHERE p.product_category_name IS NOT NULL
  AND pc.product_category_name IS NULL
GROUP BY p.product_category_name
ORDER BY products_cnt DESC, p.product_category_name;

-- Вручение раньше передачи перевозчику приводит к отрицательному интервалу.
SELECT
    order_id,
    order_delivered_carrier_date,
    order_delivered_customer_date
FROM orders
WHERE order_status = 'delivered'
  AND order_delivered_customer_date < order_delivered_carrier_date
ORDER BY order_id;

-- Один review_id может относиться к нескольким заказам.
SELECT
    review_id,
    COUNT(*) AS rvw_cnt
FROM order_reviews
GROUP BY review_id
HAVING COUNT(*) > 1
ORDER BY rvw_cnt DESC, review_id;

-- Проверяем составной ключ на исходных строках до применения ограничений.
SELECT
    review_id,
    order_id,
    COUNT(*) AS rows_cnt
FROM order_reviews_raw
GROUP BY review_id, order_id
HAVING COUNT(*) > 1;
