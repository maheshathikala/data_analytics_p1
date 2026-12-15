USE olist;

-- Row counts per table (compare with the counts printed by load_file.py)
SELECT 'customers' AS tbl, COUNT(*) AS total_rows FROM customers
UNION ALL SELECT 'geolocation', COUNT(*) FROM geolocation
UNION ALL SELECT 'order_items', COUNT(*) FROM order_items
UNION ALL SELECT 'order_payments', COUNT(*) FROM order_payments
UNION ALL SELECT 'order_reviews', COUNT(*) FROM order_reviews
UNION ALL SELECT 'orders', COUNT(*) FROM orders
UNION ALL SELECT 'products', COUNT(*) FROM products
UNION ALL SELECT 'sellers', COUNT(*) FROM sellers
UNION ALL SELECT 'product_category_name_translation', COUNT(*) FROM product_category_name_translation;

-- Count orders, unique customers, products and sellers
SELECT (SELECT COUNT(*) FROM orders) AS orders,
       (SELECT COUNT(DISTINCT customer_unique_id) FROM customers) AS unique_customers,
       (SELECT COUNT(*) FROM products) AS products,
       (SELECT COUNT(*) FROM sellers) AS sellers;

-- Date range of the data
SELECT MIN(order_purchase_timestamp) AS first_order,
       MAX(order_purchase_timestamp) AS last_order
FROM orders;

-- Spread of order_status values
SELECT order_status, COUNT(*) AS orders
FROM orders
GROUP BY order_status
ORDER BY orders DESC;

-- Orders that have no items
SELECT COUNT(*) AS orders_without_items
FROM orders o
LEFT JOIN order_items oi ON o.order_id = oi.order_id
WHERE oi.order_id IS NULL;
