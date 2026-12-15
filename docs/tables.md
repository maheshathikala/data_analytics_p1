# Olist tables: keys and what one row represents

| Table | Primary key | One row represents |
|---|---|---|
| customers | customer_id | A customer record for one order |
| orders | order_id | One order |
| order_items | order_id + order_item_id | One item inside an order |
| order_payments | order_id + payment_sequential | One payment entry for an order |
| order_reviews | review_id + order_id | One review of an order |
| products | product_id | One product |
| sellers | seller_id | One seller |
| product_category_name_translation | product_category_name | One category name in two languages |
| geolocation | none | A coordinate for a zip code prefix |

## Relationships

- orders.customer_id -> customers.customer_id
- order_items.order_id -> orders.order_id
- order_items.product_id -> products.product_id
- order_items.seller_id -> sellers.seller_id
- order_payments.order_id -> orders.order_id
- order_reviews.order_id -> orders.order_id