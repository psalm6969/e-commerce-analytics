-- Связь срока доставки и оценки заказа.
-- Один заказ имеет одинаковый вес независимо от количества отзывов.
USE olist_portfolio;

WITH ratings_by_order AS (
    SELECT
        order_id,
        AVG(review_score) AS order_avg_rating
    FROM order_reviews
    GROUP BY order_id
)
SELECT
    CASE
        WHEN DATE(o.order_delivered_customer_date) > o.order_estimated_delivery_date
            THEN 'С опозданием'
        ELSE 'Вовремя'
    END AS delivery_group,
    COUNT(*) AS orders_cnt,
    COUNT(r.order_avg_rating) AS rated_orders,
    ROUND(AVG(r.order_avg_rating), 2) AS avg_rating
FROM orders AS o
LEFT JOIN ratings_by_order AS r
    ON r.order_id = o.order_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
  AND o.order_purchase_timestamp >= '2017-02-01'
  AND o.order_purchase_timestamp < '2018-08-01'
GROUP BY delivery_group
ORDER BY orders_cnt DESC;
