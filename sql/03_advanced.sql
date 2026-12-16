select * from customers;
select * from order_items;
select * from order_payments;
select * from orders;
select * from products;
select * from sellers;
select * from geolocation;
select * from product_category_name_translation as pcnt;
select * from order_reviews;

-- 1.	Month-over-month revenue growth (LAG)
with pre_revenue as(
select date_format(order_purchase_timestamp, '%y-%m') as month,
sum(price) as revenue
from orders o join order_items io
on o.order_id=io.order_id
where order_status="delivered"
group by month

)
select month,revenue,lag(revenue) over (order by month) as p_revenue,
       ROUND(100 * (revenue - LAG(revenue) OVER (ORDER BY month))
             / NULLIF(LAG(revenue) OVER (ORDER BY month), 0), 2) AS growth_pct
             from pre_revenue
             order by month;
             
-- 2.	Running total of revenue by month (SUM OVER)
with pre_revenue as(
select date_format(order_purchase_timestamp, '%y-%m') as month,
sum(price) as revenue
from orders o join order_items io
on o.order_id=io.order_id
where order_status="delivered"
group by month

)
select month, revenue,
round(sum(revenue) over (order by month),2) as runnning_revenue
from pre_revenue
order by month;

-- 3.	Repeat customer rate using a CTE on customer_unique_id
-- D4-Q3. What share of customers ordered more than once? (delivered orders)
WITH customer_orders AS (
    SELECT c.customer_unique_id,
           COUNT(DISTINCT o.order_id) AS orders_count
    FROM orders AS o
    JOIN customers AS c ON o.customer_id = c.customer_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
)
SELECT COUNT(*) AS customers,
       SUM(orders_count > 1) AS repeat_customers,
       ROUND(100 * SUM(orders_count > 1) / COUNT(*), 2) AS repeat_rate_pct
FROM customer_orders;
