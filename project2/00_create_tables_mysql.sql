USE olist;

-- 清掉之前建的空表（安全：都还没导数据）
DROP TABLE IF EXISTS
    orders, customers, order_items, order_payments, order_reviews,
    products, sellers, geolocation, category_translation,
    olist_orders_dataset, olist_customers_dataset, olist_order_items_dataset,
    olist_order_payments_dataset, olist_order_reviews_dataset, olist_products_dataset,
    olist_sellers_dataset, olist_geolocation_dataset, product_category_name_translation;

CREATE TABLE olist_orders_dataset (
    order_id VARCHAR(32) PRIMARY KEY,
    customer_id VARCHAR(32),
    order_status VARCHAR(20),
    order_purchase_timestamp DATETIME,
    order_approved_at DATETIME,
    order_delivered_carrier_date DATETIME,
    order_delivered_customer_date DATETIME,
    order_estimated_delivery_date DATETIME
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4;

CREATE TABLE olist_customers_dataset (
    customer_id VARCHAR(32) PRIMARY KEY,
    customer_unique_id VARCHAR(32),
    customer_zip_code_prefix INT,
    customer_city VARCHAR(64),
    customer_state CHAR(2)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4;

CREATE TABLE olist_order_items_dataset (
    order_id VARCHAR(32),
    order_item_id INT,
    product_id VARCHAR(32),
    seller_id VARCHAR(32),
    shipping_limit_date DATETIME,
    price DECIMAL(10, 2),
    freight_value DECIMAL(10, 2),
    PRIMARY KEY (order_id, order_item_id)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4;

CREATE TABLE olist_order_payments_dataset (
    order_id VARCHAR(32),
    payment_sequential INT,
    payment_type VARCHAR(20),
    payment_installments INT,
    payment_value DECIMAL(10, 2),
    PRIMARY KEY (order_id, payment_sequential)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4;

CREATE TABLE olist_order_reviews_dataset (
    review_id VARCHAR(32),
    order_id VARCHAR(32),
    review_score INT,
    review_comment_title VARCHAR(255),
    review_comment_message TEXT,
    review_creation_date DATETIME,
    review_answer_timestamp DATETIME
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4;

CREATE TABLE olist_products_dataset (
    product_id VARCHAR(32) PRIMARY KEY,
    product_category_name VARCHAR(64),
    product_name_lenght INT,
    product_description_lenght INT,
    product_photos_qty INT,
    product_weight_g DOUBLE,
    product_length_cm DOUBLE,
    product_height_cm DOUBLE,
    product_width_cm DOUBLE
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4;

CREATE TABLE olist_sellers_dataset (
    seller_id VARCHAR(32) PRIMARY KEY,
    seller_zip_code_prefix INT,
    seller_city VARCHAR(64),
    seller_state CHAR(2)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4;

CREATE TABLE olist_geolocation_dataset (
    geolocation_zip_code_prefix INT,
    geolocation_lat DOUBLE,
    geolocation_lng DOUBLE,
    geolocation_city VARCHAR(64),
    geolocation_state CHAR(2)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4;

CREATE TABLE product_category_name_translation (
    product_category_name VARCHAR(64) PRIMARY KEY,
    product_category_name_english VARCHAR(64)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4;
USE olist;
SHOW TABLES;