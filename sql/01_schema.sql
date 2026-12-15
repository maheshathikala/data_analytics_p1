CREATE DATABASE IF NOT EXISTS olist;
USE olist;

-- 1. Date columns: text -> DATETIME
ALTER TABLE orders
  MODIFY order_purchase_timestamp DATETIME,
  MODIFY order_approved_at DATETIME,
  MODIFY order_delivered_carrier_date DATETIME,
  MODIFY order_delivered_customer_date DATETIME,
  MODIFY order_estimated_delivery_date DATETIME;

ALTER TABLE order_items MODIFY shipping_limit_date DATETIME;

ALTER TABLE order_reviews
  MODIFY review_creation_date DATETIME,
  MODIFY review_answer_timestamp DATETIME;

-- 2. Money columns: double -> DECIMAL(10,2)
ALTER TABLE order_items
  MODIFY price DECIMAL(10,2),
  MODIFY freight_value DECIMAL(10,2);

ALTER TABLE order_payments MODIFY payment_value DECIMAL(10,2);

-- 3. ID columns: text -> VARCHAR (needed for keys and consistent joins)
ALTER TABLE customers MODIFY customer_id VARCHAR(50);
ALTER TABLE sellers   MODIFY seller_id   VARCHAR(50);
ALTER TABLE products  MODIFY product_id  VARCHAR(50);
ALTER TABLE orders    MODIFY order_id VARCHAR(50), MODIFY customer_id VARCHAR(50);
ALTER TABLE order_items
  MODIFY order_id VARCHAR(50),
  MODIFY product_id VARCHAR(50),
  MODIFY seller_id VARCHAR(50);
ALTER TABLE order_payments MODIFY order_id VARCHAR(50);
ALTER TABLE order_reviews  MODIFY order_id VARCHAR(50), MODIFY review_id VARCHAR(50);
ALTER TABLE product_category_name_translation MODIFY product_category_name VARCHAR(100);

-- 4. Fix spelling in column names
ALTER TABLE products RENAME COLUMN product_name_lenght TO product_name_length;
ALTER TABLE products RENAME COLUMN product_description_lenght TO product_description_length;

-- 5. Primary keys
ALTER TABLE customers ADD PRIMARY KEY (customer_id);
ALTER TABLE sellers   ADD PRIMARY KEY (seller_id);
ALTER TABLE products  ADD PRIMARY KEY (product_id);
ALTER TABLE orders    ADD PRIMARY KEY (order_id);
ALTER TABLE order_items    ADD PRIMARY KEY (order_id, order_item_id);
ALTER TABLE order_payments ADD PRIMARY KEY (order_id, payment_sequential);
ALTER TABLE order_reviews  ADD PRIMARY KEY (review_id, order_id);
ALTER TABLE product_category_name_translation ADD PRIMARY KEY (product_category_name);
-- geolocation has no key: many rows per zip code prefix.

-- 6. Foreign keys
ALTER TABLE orders
  ADD CONSTRAINT fk_orders_customer FOREIGN KEY (customer_id) REFERENCES customers(customer_id);
ALTER TABLE order_items
  ADD CONSTRAINT fk_items_order   FOREIGN KEY (order_id)   REFERENCES orders(order_id),
  ADD CONSTRAINT fk_items_product FOREIGN KEY (product_id) REFERENCES products(product_id),
  ADD CONSTRAINT fk_items_seller  FOREIGN KEY (seller_id)  REFERENCES sellers(seller_id);
ALTER TABLE order_payments
  ADD CONSTRAINT fk_payments_order FOREIGN KEY (order_id) REFERENCES orders(order_id);
ALTER TABLE order_reviews
  ADD CONSTRAINT fk_reviews_order FOREIGN KEY (order_id) REFERENCES orders(order_id);
