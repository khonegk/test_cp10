INSERT INTO customers (first_name, last_name, email, city) VALUES
 ('Магомед','Алиев','magomed@example.com','Махачкала'),
 ('Али','Гаджиев','ali@example.com','Сергокала'),
 ('Вагид','Исаев','vagid@example.com','Махачкала'),
 ('Саид','Магомедов','said@example.com','Семендер'),
 ('Абакар','Омаров','abakar@example.com','Хунзах'),
 ('Хабиб','Расулов','khabib@example.com','Махачкала'),
 ('Заур','Алиев','zaur@example.com','Дербент');

INSERT INTO categories (name) VALUES ('Электроника'),('Книги'),('Одежда');

INSERT INTO products (name, category_id, price) VALUES
 ('Смартфон',1,30000.00),
 ('Наушники',1,5000.00),
 ('Зарядное устройство',1,1000.00),
 ('Планшет',1,25000.00),
 ('Учебник по SQL',2,1200.00),
 ('Роман',2,500.00),
 ('Энциклопедия',2,2500.00),
 ('Куртка',3,7000.00),
 ('Футболка',3,1500.00),
 ('Кроссовки',3,6000.00);

-- Даты считаются от текущей даты, чтобы запросы "текущий месяц" и "прошлый год" имели данные
INSERT INTO orders (customer_id, order_date) VALUES
 (1, date_trunc('month', CURRENT_DATE)::date),                      -- 1: текущий месяц
 (2, date_trunc('month', CURRENT_DATE)::date),                      -- 2: текущий месяц
 (1, date_trunc('month', CURRENT_DATE)::date),                      -- 3: текущий месяц
 (3, (date_trunc('month', CURRENT_DATE) - interval '40 days')::date),-- 4: ранее
 (4, make_date(EXTRACT(YEAR FROM CURRENT_DATE)::int - 1, 5, 10)),   -- 5: прошлый год
 (5, make_date(EXTRACT(YEAR FROM CURRENT_DATE)::int - 1, 8, 20)),   -- 6: прошлый год
 (3, make_date(EXTRACT(YEAR FROM CURRENT_DATE)::int - 2, 3, 15)),   -- 7: позапрошлый год
 (6, make_date(EXTRACT(YEAR FROM CURRENT_DATE)::int - 1, 12, 31));  -- 8: последний день прошлого года (граница)

INSERT INTO order_items (order_id, product_id, quantity, unit_price) VALUES
 (1,1,1,30000.00),(1,5,2,1200.00),
 (2,2,1,5000.00),(2,9,3,1500.00),
 (3,3,2,1000.00),
 (4,8,1,7000.00),(4,1,1,28000.00),
 (5,5,1,1200.00),
 (6,2,2,5000.00),(6,3,1,1000.00),
 (7,9,1,1500.00),
 (8,6,4,500.00);
