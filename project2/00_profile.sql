-- 1) 各表规模
SELECT 'orders' AS t, count(*) AS n FROM orders
UNION ALL SELECT 'customers', count(*) FROM customers
UNION ALL SELECT 'order_items', count(*) FROM order_items
UNION ALL SELECT 'order_payments', count(*) FROM order_payments
UNION ALL SELECT 'order_reviews', count(*) FROM order_reviews
UNION ALL SELECT 'products', count(*) FROM products
UNION ALL SELECT 'sellers', count(*) FROM sellers
UNION ALL SELECT 'geolocation', count(*) FROM geolocation
UNION ALL SELECT 'category_translation', count(*) FROM category_translation;

-- 2) 订单状态分布
SELECT order_status, count(*) AS n
FROM orders
GROUP BY 1
ORDER BY 2 DESC;

-- 3) 时间范围与边界月份
SELECT strftime(order_purchase_timestamp, '%Y-%m') AS ym, count(*) AS n
FROM orders
GROUP BY 1
ORDER BY 1;

-- 4) 已知数据质量点
SELECT
    count(*) FILTER (WHERE order_delivered_customer_date IS NULL) AS delivered_time_null,
    count(*) FILTER (WHERE order_approved_at IS NULL) AS approved_time_null,
    count(*) FILTER (WHERE order_estimated_delivery_date IS NULL) AS estimated_time_null
FROM orders;

-- 5) 一个订单可能有多条评价 / 多个支付记录 / 多个商品行
SELECT 'reviews_per_order' AS check_item, count(*) AS multi_rows
FROM (SELECT order_id FROM order_reviews GROUP BY 1 HAVING count(*) > 1)
UNION ALL
SELECT 'payments_per_order', count(*)
FROM (SELECT order_id FROM order_payments GROUP BY 1 HAVING count(*) > 1)
UNION ALL
SELECT 'items_per_order', count(*)
FROM (SELECT order_id FROM order_items GROUP BY 1 HAVING count(*) > 1);

-- 6) 客户表: customer_id 是"每单一个"，customer_unique_id 才是"同一个人"
SELECT count(*) AS customer_rows, count(DISTINCT customer_unique_id) AS unique_persons
FROM customers;
