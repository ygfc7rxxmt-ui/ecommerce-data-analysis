USE olist;

RENAME TABLE
    olist_orders_dataset TO orders,
    olist_customers_dataset TO customers,
    olist_order_items_dataset TO order_items,
    olist_order_payments_dataset TO order_payments,
    olist_order_reviews_dataset TO order_reviews,
    olist_products_dataset TO products,
    olist_sellers_dataset TO sellers,
    olist_geolocation_dataset TO geolocation,
    product_category_name_translation TO category_translation;
