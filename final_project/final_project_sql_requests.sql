
-- 1.Все заказы конкретного покупателя и их статусы, зная его email

CREATE OR REPLACE VIEW customer_orders AS 
	SELECT c.customer_id, c.first_name, c.last_name, c.email, 
		   o.order_id
	FROM store.customers c
	JOIN store.orders o ON o.customer_id = c.customer_id;

SELECT co.email, co.order_id, p.status AS status_payment,
CASE 
	WHEN p.status = 'captured' THEN sh.status
	ELSE 'not paid'
END AS delivery_status
FROM customer_orders co
JOIN store.payments p ON p.order_id = co.order_id
JOIN store.shipments sh ON sh.order_id = co.order_id
WHERE email = 'phillip.francis3@example.com';

-- 2.топ 5 стран по количеству покупок

with strongest_country_orders AS (
	SELECT 
	c.country,
	count(*) AS value_orders_in_country
	FROM store.customers c 
	JOIN store.orders o ON o.customer_id = c.customer_id
	JOIN store.payments p ON p.order_id = o.order_id 
	WHERE p.status = 'captured'
	GROUP BY c.country
)

SELECT * FROM strongest_country_orders 
ORDER BY value_orders_in_country DESC
LIMIT 5;

-- 3.Самые частые покупатели
-- использую VIEW из первого запроса 


SELECT customer_id, first_name, last_name, count(*) AS count_of_orders 
FROM customer_orders
GROUP BY customer_id, first_name, last_name
ORDER BY count_of_orders DESC; 

-- 4.Какую категорию товаров чаще всего возвращают 
-- относительно того, сколько покупают


WITH product_returns AS (
	SELECT 
	p.category,
	sum(oi.quantity)  AS total_returned_quantity
	FROM store.products p
	JOIN store.order_items oi ON oi.product_id = p.product_id 
	JOIN store.returns r ON r.order_item_id = oi.order_item_id 
	GROUP BY p.category
	ORDER BY sum(oi.quantity) DESC 
),


product_orders AS (
SELECT 	
	p.category, 
	sum(oi.quantity) AS total_ordered_quantity
FROM store.products p 
JOIN store.order_items oi ON oi.product_id = p.product_id 
GROUP BY p.category
)

SELECT pr.category,
	   pr.total_returned_quantity,
	   po.total_ordered_quantity,
	   round(100.0 * total_returned_quantity / total_ordered_quantity, 2) 
	   AS percent_of_returned
FROM product_returns pr 
JOIN product_orders po ON pr.category = po.category
ORDER BY percent_of_returned DESC;
	   
-- 5.оплаченные заказы, но еще недоставленные

CREATE TEMP TABLE order_in_transit AS ( 
SELECT 
	  o.order_id, sh.carrier, sh.tracking_number, sh.shipped_at
FROM store.orders o 
JOIN store.shipments sh ON sh.order_id = o.order_id 
JOIN store.payments p ON p.order_id = o.order_id 
WHERE p.status = 'captured' AND sh.status = 'in_transit'
);

SELECT * FROM order_in_transit;

-- 6.Сколько заказов в пути у каждой компании доставки 

SELECT t.carrier, count(*) AS order_carrier_quantity 
FROM order_in_transit t 
GROUP BY t.carrier
ORDER BY count(*) DESC;

-- 7.сколько у каждой компании доставки возвратов, из-за целостности товара

CREATE OR REPLACE VIEW store.order_returned_damaged AS (
    SELECT DISTINCT 
        oi.order_id
    FROM store.order_items oi
    JOIN store.returns r ON r.order_item_id = oi.order_item_id
    WHERE r.reason = 'damaged'
);


SELECT
    sh.carrier, 
    COUNT(*) AS carrier_quantity_returned 
FROM store.order_returned_damaged d
JOIN store.shipments sh ON d.order_id = sh.order_id
GROUP BY sh.carrier
ORDER BY carrier_quantity_returned DESC;

-- 8. общая информация о каждом покупателе (уровень лояльности, сколько денег принес...)
-- MATERIALIZED VIEW

CREATE MATERIALIZED VIEW mv_customer_report AS
WITH customer_data AS (
SELECT
o.customer_id,
COUNT(DISTINCT o.order_id) AS all_orders,
SUM(oi.quantity * oi.unit_price) AS total_sales,
SUM(oi.quantity * p.unit_cost) AS all_costs,
SUM(CASE WHEN r.return_id IS NOT NULL THEN r.refund_amount ELSE 0 END) AS returned_money,
COUNT(r.return_id) AS returned_count
FROM store.orders o
JOIN store.order_items oi ON o.order_id = oi.order_id
JOIN store.products p ON oi.product_id = p.product_id
LEFT JOIN store.returns r ON oi.order_item_id = r.order_item_id
GROUP BY o.customer_id
)
SELECT
c.customer_id,
c.first_name, c.last_name,
c.loyalty_tier AS user_level,
c.country,
cd.all_orders,
cd.total_sales,
(cd.total_sales - cd.all_costs - cd.returned_money) AS final_money,
ROUND(CAST(cd.returned_count AS NUMERIC) / NULLIF(cd.all_orders, 0) * 100, 2) AS return_percent 
FROM store.customers c
LEFT JOIN customer_data cd ON c.customer_id = cd.customer_id;

SELECT * FROM mv_customer_report;

-- 9.Топ-клиенты по прибыли из Германии 

CREATE INDEX ON mv_customer_report(country);

SELECT * FROM mv_customer_report
WHERE country = 'Germany'
ORDER BY final_money DESC;

-- 10.Клиенты, которые имеют высокий уровень лояльности и  процент возвратов 50 

CREATE INDEX idx_vip_returners 
ON mv_customer_report (user_level, return_percent) 
WHERE return_percent > 50;

EXPLAIN ANALYZE
SELECT * 
FROM mv_customer_report 
WHERE return_percent > 50
  AND user_level = 'Gold'; 

-- 11.Сколько денег заработано по каждой стране
-- Сколько денег принес каждый уровень лояльности
-- Какая общая выручка всей компании

SELECT 
    country, 
    user_level, 
    SUM(total_sales) AS profit
FROM mv_customer_report
GROUP BY GROUPING SETS (
    (country),      
    (user_level),   
    ()             
)
ORDER BY country, user_level;
