# ER-диаграмма Olist

Схема показывает ключи и основные поля аналитических таблиц MySQL. Связи взяты из [скрипта создания таблиц](../sql/01_create_schema.sql).

```mermaid
erDiagram
    direction LR

    customers ||..o{ orders : "оформляет"
    orders ||--o{ order_items : "содержит позиции"
    orders ||--o{ order_payments : "содержит платежи"
    orders ||--o{ order_reviews : "получает отзывы"
    products ||..o{ order_items : "входит в позиции"
    sellers ||..o{ order_items : "продаёт позиции"

    customers {
        varchar customer_id PK
        varchar customer_unique_id
        char customer_zip_code_prefix
        char customer_state
    }

    orders {
        varchar order_id PK
        varchar customer_id FK
        varchar order_status
        datetime order_purchase_timestamp
        datetime order_delivered_customer_date
        date order_estimated_delivery_date
    }

    order_items {
        varchar order_id PK, FK
        smallint order_item_id PK
        varchar product_id FK
        varchar seller_id FK
        decimal price
        decimal freight_value
    }

    order_payments {
        varchar order_id PK, FK
        smallint payment_sequential PK
        varchar payment_type
        decimal payment_value
    }

    order_reviews {
        varchar review_id PK
        varchar order_id PK, FK
        tinyint review_score
        datetime review_answer_timestamp
    }

    products {
        varchar product_id PK
        varchar product_category_name
    }

    sellers {
        varchar seller_id PK
        char seller_zip_code_prefix
        char seller_state
    }

    product_category_name_translation {
        varchar product_category_name PK
        varchar product_category_name_english
    }

    geolocation {
        bigint geolocation_id PK
        char geolocation_zip_code_prefix
        double geolocation_lat
        double geolocation_lng
    }
```

`||` означает ровно одну строку, `o{` — ноль или больше строк. Сплошная линия означает, что внешний ключ входит в первичный ключ дочерней таблицы. Пунктир показывает связь через поле вне первичного ключа дочерней таблицы.

- Для повторных покупок заказы группируют по `customers.customer_unique_id`. Связь таблиц `orders` и `customers` проходит по `customer_id`.
- Справочник переводов соединяется с `products` через `LEFT JOIN` по `product_category_name`. В Olist у двух категорий нет перевода.
- В `geolocation` много строк на один почтовый префикс. Чтобы использовать таблицу для анализа на уровне заказа, сначала нужно получить одну географическую запись на префикс по выбранному правилу.
