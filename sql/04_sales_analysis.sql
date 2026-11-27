-- Продажи товаров в доставленных заказах, BRL.
USE olist_portfolio;

-- Продажи, число заказов и средний чек за весь доступный период.
SELECT
    SUM(oi.price) AS merchandise_sales_brl,
    COUNT(DISTINCT o.order_id) AS orders_cnt,
    ROUND(SUM(oi.price) / NULLIF(COUNT(DISTINCT o.order_id), 0), 2) AS avg_order_value_brl
FROM orders AS o
INNER JOIN order_items AS oi
    ON oi.order_id = o.order_id
WHERE o.order_status = 'delivered';

-- Динамика продаж по месяцу покупки.
-- Сравнение охватывает непрерывный период с февраля 2017 по июль 2018.
WITH monthly_sales AS (
    SELECT
        DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS purchase_month,
        SUM(oi.price) AS merchandise_sales_brl,
        COUNT(DISTINCT o.order_id) AS orders_cnt,
        ROUND(SUM(oi.price) / NULLIF(COUNT(DISTINCT o.order_id), 0), 2) AS avg_order_value_brl
    FROM orders AS o
    INNER JOIN order_items AS oi
        ON oi.order_id = o.order_id
    WHERE o.order_status = 'delivered'
      AND o.order_purchase_timestamp >= '2017-02-01'
      AND o.order_purchase_timestamp < '2018-08-01'
    GROUP BY purchase_month
),
monthly_with_previous AS (
    SELECT
        purchase_month,
        merchandise_sales_brl,
        orders_cnt,
        avg_order_value_brl,
        LAG(merchandise_sales_brl) OVER (ORDER BY purchase_month) AS previous_month_sales_brl
    FROM monthly_sales
)
SELECT
    purchase_month,
    merchandise_sales_brl,
    orders_cnt,
    avg_order_value_brl,
    previous_month_sales_brl,
    ROUND(
        100 * (merchandise_sales_brl - previous_month_sales_brl)
            / NULLIF(previous_month_sales_brl, 0),
        2
    ) AS mom_pct
FROM monthly_with_previous
ORDER BY purchase_month;

-- Продажи по категориям и доля в общей сумме за тот же период.
WITH category_sales AS (
    SELECT
        COALESCE(p.product_category_name, 'unknown') AS category,
        SUM(oi.price) AS merchandise_sales_brl
    FROM orders AS o
    INNER JOIN order_items AS oi
        ON oi.order_id = o.order_id
    INNER JOIN products AS p
        ON p.product_id = oi.product_id
    WHERE o.order_status = 'delivered'
      AND o.order_purchase_timestamp >= '2017-02-01'
      AND o.order_purchase_timestamp < '2018-08-01'
    GROUP BY category
)
SELECT
    category,
    merchandise_sales_brl,
    ROUND(
        100 * merchandise_sales_brl / NULLIF(SUM(merchandise_sales_brl) OVER (), 0),
        2
    ) AS sales_share_pct
FROM category_sales
ORDER BY merchandise_sales_brl DESC, category;
