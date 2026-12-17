select * from customers;
select * from order_items;
select * from order_payments;
select * from orders;
select * from products;
select * from sellers;
select * from geolocation;
select * from product_category_name_translation as pcnt;
select * from order_reviews;

-- 1.	Top 3 products in each category (ROW_NUMBER or RANK)

-- Top 3 products in each category by revenue (delivered orders only)
WITH product_sales AS (
    SELECT
        p.product_category_name AS category,
        oi.product_id,
        SUM(oi.price) AS revenue
    FROM order_items oi
    JOIN orders o
        ON oi.order_id = o.order_id
    JOIN products p
        ON oi.product_id = p.product_id
    WHERE o.order_status = 'delivered'
    GROUP BY p.product_category_name, oi.product_id
),
ranked AS (
    SELECT
        category,
        product_id,
        ROUND(revenue, 2) AS revenue,
        RANK() OVER (PARTITION BY category ORDER BY revenue DESC) AS rnk
    FROM product_sales
)
SELECT
    category,
    product_id,
    revenue,
    rnk
FROM ranked
WHERE rnk <= 3
ORDER BY category, rnk;

-- 2.	Late deliveries: actual vs. estimated delivery date

-- Query A: order-level view with days early/late and a status label
SELECT
    order_id,
    order_estimated_delivery_date AS estimated_date,
    order_delivered_customer_date AS actual_date,
    DATEDIFF(order_delivered_customer_date, order_estimated_delivery_date) AS days_difference,
    CASE
        WHEN DATEDIFF(order_delivered_customer_date, order_estimated_delivery_date) > 0 THEN 'Late'
        ELSE 'On time / Early'
    END AS delivery_status
FROM orders
WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NOT NULL
ORDER BY days_difference DESC;

-- 3.	Seller ranking by average review score, with a minimum order count

-- Seller ranking by average review score (minimum 30 delivered, reviewed orders)
WITH seller_orders AS (
    -- one row per seller per order, so multi-item orders aren't counted twice
    SELECT DISTINCT
        oi.seller_id,
        oi.order_id
    FROM order_items oi
    JOIN orders o
        ON oi.order_id = o.order_id
    WHERE o.order_status = 'delivered'
),
seller_stats AS (
    SELECT
        so.seller_id,
        COUNT(DISTINCT so.order_id) AS total_orders,
        ROUND(AVG(r.review_score), 2) AS avg_review_score
    FROM seller_orders so
    JOIN order_reviews r
        ON so.order_id = r.order_id
    GROUP BY so.seller_id
    HAVING COUNT(DISTINCT so.order_id) >= 30
)
SELECT
    seller_id,
    total_orders,
    avg_review_score,
    RANK() OVER (ORDER BY avg_review_score DESC, total_orders DESC) AS seller_rank
FROM seller_stats
ORDER BY seller_rank;

-- 4.	One VIEW that joins orders, items, products, customers and reviews. You will reuse it in Python and the dashboard.

CREATE OR REPLACE VIEW vw_order_details AS
SELECT
    o.order_id,
    oi.order_item_id,
    o.order_status,
    o.order_purchase_timestamp,
    DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS order_month,

    -- customer
    c.customer_unique_id,
    c.customer_city,
    c.customer_state,

    -- product and seller
    oi.product_id,
    oi.seller_id,
    p.product_category_name,

    -- money
    oi.price,
    oi.freight_value,

    -- review (one value per order)
    r.review_score,

    -- delivery
    o.order_delivered_customer_date,
    o.order_estimated_delivery_date,
    DATEDIFF(o.order_delivered_customer_date, o.order_purchase_timestamp) AS delivery_days,
    CASE
        WHEN o.order_delivered_customer_date IS NULL THEN NULL
        WHEN DATEDIFF(o.order_delivered_customer_date, o.order_estimated_delivery_date) > 0 THEN 1
        ELSE 0
    END AS is_late
FROM orders o
JOIN customers c
    ON o.customer_id = c.customer_id
JOIN order_items oi
    ON o.order_id = oi.order_id
LEFT JOIN products p
    ON oi.product_id = p.product_id
LEFT JOIN (
    SELECT order_id, AVG(review_score) AS review_score
    FROM order_reviews
    GROUP BY order_id
) r
    ON o.order_id = r.order_id;
    
--     Check the view before you use it
    SELECT COUNT(*) FROM vw_order_details;   -- should equal the next number
SELECT COUNT(*) FROM order_items;

SELECT ROUND(SUM(price), 2) FROM vw_order_details;   -- should equal the next number
SELECT ROUND(SUM(price), 2) FROM order_items;
-- How to use it
-- revenue by state (delivered only)
SELECT customer_state, ROUND(SUM(price), 2) AS revenue
FROM vw_order_details
WHERE order_status = 'delivered'
GROUP BY customer_state
ORDER BY revenue DESC;