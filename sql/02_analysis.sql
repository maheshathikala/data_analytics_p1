select * from customers;
select * from order_items;
select * from order_payments;
select * from orders;
select * from products;
select * from sellers;
select * from geolocation;
select * from product_category_name_translation as pcnt;
select * from order_reviews;

-- 1.	Monthly revenue and order count
select DATE_FORMAT(order_purchase_timestamp, '%y-%m') as month,
sum(price) as revenue,  COUNT(DISTINCT o.order_id) as order_count
from orders as o join order_items as oi 
on o.order_id=oi.order_id
where order_status="delivered"
group by month
order by month;

-- 2.	Top 10 categories by revenue (use the translation table for English names)
select COALESCE(t.product_category_name_english, p.product_category_name, 'unknown') AS category,
Round(sum(price),2) as revenue
from order_items as oi join products p on oi.product_id=p.product_id  
join orders o
on o.order_id=oi.order_id
LEFT JOIN product_category_name_translation AS t
       ON p.product_category_name = t.product_category_name
where order_status="delivered"
group by category
order by revenue desc
limit 10;

-- 3.	Orders and revenue by customer state
select count(DISTINCT o.order_id) as orders_count, Round(sum(price),2) as revenue, customer_state
from orders o join order_items oi
on o.order_id=oi.order_id
join customers c on o.customer_id= c.customer_id
where order_status="delivered"
group by customer_state
order by customer_state asc;

-- 4.	Payment type split

-- Q4. Which payment methods are most used? (delivered orders)
SELECT p.payment_type,
       COUNT(DISTINCT p.order_id) AS orders_count,
       ROUND(SUM(p.payment_value), 2) AS total_paid,
       ROUND(100 * SUM(p.payment_value) / SUM(SUM(p.payment_value)) OVER (), 2) AS pct_of_total
FROM order_payments AS p
JOIN orders AS o ON p.order_id = o.order_id
WHERE o.order_status = 'delivered'
GROUP BY p.payment_type
ORDER BY total_paid DESC;

-- Q5. Average delivery days (purchase to delivery)

SELECT ROUND(AVG(TIMESTAMPDIFF(HOUR, order_purchase_timestamp, order_delivered_customer_date)) / 24, 1) AS avg_delivery_days
FROM orders
WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NOT NULL;
  
  -- Q6. How many orders were delivered vs canceled?
SELECT order_status, COUNT(*) AS orders_count
FROM orders
WHERE order_status IN ('delivered', 'canceled')
GROUP BY order_status;

-- •	Use HAVING to find categories with more than 500 orders.
select COALESCE(t.product_category_name_english, p.product_category_name, 'unknown') AS category,
count(DISTINCT order_id) as orders_count
from order_items oi join products p 
on oi.product_id=p.product_id
LEFT JOIN product_category_name_translation AS t
       ON p.product_category_name = t.product_category_name
where order_status="delivered"
group by category
having orders_count > 500
order by order_count desc;

-- Practice 3. Compare the row counts
SELECT COUNT(*) AS total_orders FROM orders;

SELECT COUNT(*) AS inner_join_rows
FROM orders o
INNER JOIN order_reviews r ON o.order_id = r.order_id;

SELECT COUNT(*) AS left_join_rows
FROM orders o
LEFT JOIN order_reviews r ON o.order_id = r.order_id;

SELECT COUNT(*) AS orders_without_review
FROM orders o
LEFT JOIN order_reviews r ON o.order_id = r.order_id
WHERE r.order_id IS NULL;

-- Practice 2. Categories with more than 500 delivered orders
SELECT COALESCE(t.product_category_name_english, p.product_category_name, 'unknown') AS category,
       COUNT(DISTINCT oi.order_id) AS orders_count
FROM order_items AS oi
JOIN products AS p ON oi.product_id = p.product_id
JOIN orders AS o ON oi.order_id = o.order_id
LEFT JOIN product_category_name_translation AS t
       ON p.product_category_name = t.product_category_name
WHERE o.order_status = 'delivered'
GROUP BY category
HAVING COUNT(DISTINCT oi.order_id) > 500
ORDER BY orders_count DESC;


