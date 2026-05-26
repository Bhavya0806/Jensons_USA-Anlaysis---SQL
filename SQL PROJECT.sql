# 1 Find the total number of products sold by each store along with the store name.
SELECT stores.store_name,
SUM(order_items.quantity) as total_products_sold
FROM stores
JOIN orders 
ON stores.store_id = orders.store_id
JOIN order_items 
ON orders.order_id = order_items.order_id
GROUP BY stores.store_name;

# 2 Calculate the cumulative sum of quantities sold for each product over time.
WITH sales_data AS (
    SELECT order_items.product_id, products.product_name,
        orders.order_date, or0der_items.quantity FROM order_items
JOIN orders ON order_items.order_id = orders.order_id
JOIN products ON order_items.product_id = products.product_id)

SELECT product_id, product_name, order_date, quantity,
SUM(quantity) OVER (PARTITION BY product_id
ORDER BY order_date) AS cumulative_quantity_sold
FROM sales_data;

# 3 Find the product with the highest total sales (quantity * price) for each category.
SELECT categories.category_name, products.product_name,
SUM(order_items.quantity * order_items.list_price) AS total_sales
FROM categories
JOIN products
ON 
categories.category_id = products.category_id
JOIN order_items
ON 
products.product_id = order_items.product_id
GROUP BY categories.category_name, products.product_name
 ORDER BY categories.category_name,
    total_sales DESC;
    
# 4 Find the customer who spent the most money on orders.
WITH customer_spending AS 
(SELECT customers.customer_id,
CONCAT(customers.first_name, ' ', customers.last_name) AS customer_name,
SUM(order_items.quantity *order_items.list_price * (1 - order_items.discount /100)) AS total_spent
FROM customers
JOIN orders ON 
customers.customer_id = orders.customer_id
JOIN order_items ON
orders.order_id = order_items.order_id
GROUP BY customers.customer_id, customer_name)

SELECT * FROM customer_spending
ORDER BY total_spent DESC
LIMIT 1;

# 5 Find the highest-priced product for each category name.
WITH ranked_products AS (
SELECT categories.category_name, products.product_name, products.list_price,
ROW_NUMBER() OVER ( PARTITION BY categories.category_name
            ORDER BY products.list_price DESC) AS rn
FROM categories
JOIN products
ON
categories.category_id = products.category_id)
SELECT category_name, product_name, list_price FROM ranked_products
WHERE rn = 1;

# 6 Find the total number of orders placed by each customer per store.
WITH customer_orders AS 
(SELECT customers.customer_id, CONCAT(customers.first_name, ' ', customers.last_name)
	AS customer_name, stores.store_name, COUNT(orders.order_id) AS total_orders
    FROM customers
JOIN orders ON 
customers.customer_id = orders.customer_id
JOIN stores ON 
orders.store_id = stores.store_id
GROUP BY customers.customer_id, customer_name, stores.store_name)
SELECT * FROM customer_orders
ORDER BY customer_name;

# 7 Find the names of staff members who have not made any sales.
SELECT CONCAT(staffs.first_name, ' ', staffs.last_name) AS staff_name
FROM staffs
LEFT JOIN orders
ON 
staffs.staff_id = orders.staff_id
WHERE orders.order_id IS NULL;

# 8 Find the top 3 most sold products in terms of quantity.
SELECT products.product_name,
SUM(order_items.quantity) AS total_quantity_sold
FROM products
JOIN order_items ON 
products.product_id = order_items.product_id
GROUP BY products.product_name
ORDER BY total_quantity_sold DESC
LIMIT 3;

# 9 Find the median value of the price list. 
WITH price_data AS (
SELECT list_price,
ROW_NUMBER() OVER (ORDER BY list_price) AS row_num,
COUNT(*) OVER () AS total_rows FROM products )
SELECT AVG ( CASE
WHEN total_rows % 2 = 1 
AND row_num = (total_rows + 1) / 2
THEN list_price
WHEN total_rows % 2 = 0 
AND (row_num = total_rows / 2
OR row_num = (total_rows / 2) + 1)
THEN list_price END) AS median_price
FROM price_data;

# 10 List all products that have never been ordered.(use Exists)
SELECT product_name FROM products 
WHERE NOT EXISTS (SELECT 1
FROM order_items 
WHERE products.product_id = order_items.product_id
);

# 11 List the names of staff members who have made more sales than the average number of sales by all staff members.
WITH staff_sales AS (
SELECT staffs.staff_id,
CONCAT(staffs.first_name, ' ', staffs.last_name) AS staff_name,
COUNT(orders.order_id) AS total_sales FROM staffs
LEFT JOIN orders
ON 
staffs.staff_id = orders.staff_id
GROUP BY staffs.staff_id, staff_name)
SELECT staff_name, total_sales
FROM staff_sales
WHERE total_sales > (SELECT AVG(total_sales)FROM staff_sales);

# 12 Identify the customers who have ordered all types of products (i.e., from every category).
SELECT customers.customer_id,
CONCAT(customers.first_name, ' ', customers.last_name) AS customer_name
FROM customers
JOIN orders ON 
customers.customer_id = orders.customer_id
JOIN order_items ON 
orders.order_id = order_items.order_id
JOIN products ON 
order_items.product_id = products.product_id
GROUP BY customers.customer_id, customer_name
HAVING COUNT(DISTINCT products.category_id) = (SELECT COUNT(*)FROM categories);