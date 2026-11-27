-- Доля покупателей с повторными доставленными заказами в выбранном периоде.
USE olist_portfolio;

WITH customer_orders AS (
    SELECT
        c.customer_unique_id,
        COUNT(*) AS orders_cnt
    FROM orders AS o
    INNER JOIN customers AS c
        ON c.customer_id = o.customer_id
    WHERE o.order_status = 'delivered'
      AND o.order_purchase_timestamp >= '2017-02-01'
      AND o.order_purchase_timestamp < '2018-08-01'
    GROUP BY c.customer_unique_id
)
SELECT
    COUNT(*) AS customers_cnt,
    SUM(CASE WHEN orders_cnt > 1 THEN 1 ELSE 0 END) AS repeat_customers_cnt,
    ROUND(
        100 * SUM(CASE WHEN orders_cnt > 1 THEN 1 ELSE 0 END)
            / NULLIF(COUNT(*), 0),
        2
    ) AS repeat_customers_pct
FROM customer_orders;

-- RFM: продажи товаров по сегментам покупателей.
-- R измеряется в днях до 2018-08-01, F — в доставленных заказах, M — в BRL.
-- Пороги R и M взяты из 25-го и 75-го процентилей выборки.
WITH order_totals AS (
    SELECT
        o.order_id,
        c.customer_unique_id,
        o.order_purchase_timestamp,
        SUM(oi.price) AS order_total
    FROM orders AS o
    INNER JOIN customers AS c
        ON c.customer_id = o.customer_id
    INNER JOIN order_items AS oi
        ON oi.order_id = o.order_id
    WHERE o.order_status = 'delivered'
      AND o.order_purchase_timestamp >= '2017-02-01'
      AND o.order_purchase_timestamp < '2018-08-01'
    GROUP BY o.order_id, c.customer_unique_id, o.order_purchase_timestamp
),
customer_rfm AS (
    SELECT
        customer_unique_id,
        DATEDIFF('2018-08-01', MAX(order_purchase_timestamp)) AS recency_days,
        COUNT(*) AS frequency,
        SUM(order_total) AS monetary
    FROM order_totals
    GROUP BY customer_unique_id
),
rfm_scores AS (
    SELECT
        customer_unique_id,
        monetary,
        CASE
            WHEN recency_days <= 105 THEN 3
            WHEN recency_days <= 323 THEN 2
            ELSE 1
        END AS r_score,
        CASE
            WHEN frequency >= 3 THEN 3
            WHEN frequency = 2 THEN 2
            ELSE 1
        END AS f_score,
        CASE
            WHEN monetary >= 154.90 THEN 3
            WHEN monetary >= 47.90 THEN 2
            ELSE 1
        END AS m_score
    FROM customer_rfm
),
rfm_segments AS (
    SELECT
        customer_unique_id,
        monetary,
        CASE
            WHEN r_score = 3 AND f_score >= 2 AND m_score = 3
                THEN 'Недавние повторные с высокой суммой покупок'
            WHEN r_score = 1 AND m_score = 3
                THEN 'Давно не покупали, высокая сумма покупок'
            WHEN r_score = 3 AND f_score = 1
                THEN 'Недавние с одним заказом'
            ELSE 'Остальные'
        END AS segment
    FROM rfm_scores
)
SELECT
    segment,
    COUNT(*) AS customers_cnt,
    SUM(monetary) AS sales_brl
FROM rfm_segments
GROUP BY segment
ORDER BY sales_brl DESC, segment;
