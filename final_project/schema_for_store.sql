CREATE TABLE store.customers (
	customer_id integer PRIMARY KEY, -- id покупателя
	first_name text NOT NULL, -- имя покупателя
	last_name text NOT NULL, -- фамилия
	email text NOT NULL UNIQUE, -- почта
	phone text, -- телефон покупателя
	country text NOT NULL, -- страна покупателя
	city text NOT NULL, -- город покупателя
	signup_date date NOT NULL, -- когда зарег-лся 
	loyalty_tier text NOT NULL, -- лояльная программа
	marketing_opt_in boolean NOT NULL -- разрешил ли покупатель отправлять на почту рекламу
)

CREATE TABLE store.products (
	product_id integer PRIMARY KEY,-- id продукта
	sku text NOT NULL UNIQUE, -- артикул товара на складе
	product_name text NOT NULL UNIQUE, -- название товара
	category text NOT NULL, -- категория товара (акссесуары...)
	brand text NOT NULL, -- бренд товара
	unit_price numeric(12, 2) NOT NULL, -- за сколько продается
	unit_cost NUMERIC(12, 2) NOT NULL, -- за сколько магазин купил (себестоимость)
	weight_kg numeric(6, 2), -- вес товара
	is_active boolean NOT NULL, --продается или нет
	created_at date NOT NULL -- когда товар появился в магазине
)

CREATE TABLE store.orders (
	order_id integer PRIMARY KEY, -- id заказа
	customer_id integer NOT NULL REFERENCES -- id покупателя
	store.customers(customer_id), 
	order_date timestamp NOT NULL, -- дата сделки 
	status text NOT NULL, -- статус заказа (доставлен, вернули)
	channel text NOT NULL, -- откуда оформлен заказ (сайт, приложение)
	subtotal numeric(12, 2) NOT NULL, -- цена без учета скидок и накладных расходов
	discount_amount numeric(12, 2) NOT NULL, -- сумма скидки
	shipping_fee numeric(8, 2) NOT NULL, -- сумма доставки
	tax_amount numeric(12, 2) NOT NULL, --сумма налога
	total_amount numeric(12, 2) NOT NULL, --конечная сумма заказа
	currency text NOT NULL -- в чем оплата (USD, EU...)
)

CREATE TABLE store.order_items (
	order_item_id integer PRIMARY KEY, -- уникальный номер строчки в  чеке
	order_id integer NOT NULL REFERENCES store.orders(order_id), -- id сделки 
	product_id integer NOT NULL  REFERENCES  -- id товара
	store.products(product_id),
	quantity integer NOT NULL, -- кол-во товара
	unit_price numeric(12, 2) NOT NULL, -- стоимость одной
	line_total numeric(12, 2) NOT NULL -- общая стоимость
)

CREATE TABLE store.payments (
	payment_id integer PRIMARY KEY, -- id платежа
	order_id integer NOT NULL UNIQUE REFERENCES store.orders(order_id), -- id заказа 
	method text NOT NULL, -- способ оплаты(card, paypal)
	amount numeric(12, 2) NOT NULL, --сумма оплаты
	paid_at timestamp NOT NULL, -- дата оплаты
	status text NOT NULL -- статус оплаты
)



CREATE TABLE store.returns(
	return_id integer PRIMARY KEY, -- id возврата
	order_item_id integer NOT NULL UNIQUE REFERENCES -- id заказ-товар
	store.order_items(order_item_id),
	reason text NOT NULL, --причина возврата
	refund_amount numeric(12, 2) NOT NULL, -- сколько вернули денег
	requested_at date NOT NULL, -- когда подана заявка на возврат
	status text NOT NULL -- статус возврата
)

CREATE TABLE store.shipments (  
	shipment_id integer PRIMARY KEY, --id доставки 
	order_id integer NOT NULL UNIQUE REFERENCES -- id заказа
	store.orders(order_id), 
	carrier text NOT NULL, -- служба доставки 
	tracking_number text NOT NULL UNIQUE, -- трек-номер для отслеживания доставки
	shipped_at date NOT NULL, -- момент, когда посылка покинула слад
	delivered_at date, -- момент, когда посылка доставлена покупателю
	status text NOT NULL -- статус (доставлен или нет)
)

