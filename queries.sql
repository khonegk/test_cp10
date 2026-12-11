-- Запрос 1. Клиенты с заказами в текущем месяце, по убыванию общей суммы заказов
SELECT c.customer_id, c.last_name, c.first_name,
       SUM(oi.quantity * oi.unit_price) AS total_amount
FROM customers c
JOIN orders o       ON o.customer_id = c.customer_id
JOIN order_items oi ON oi.order_id = o.order_id
WHERE o.order_date >= date_trunc('month', CURRENT_DATE)
  AND o.order_date <  date_trunc('month', CURRENT_DATE) + INTERVAL '1 month'
GROUP BY c.customer_id, c.last_name, c.first_name
ORDER BY total_amount DESC;

-- Запрос 2. Продукты с ценой выше средней по своей категории, по возрастанию цены
SELECT p.product_id, p.name, cat.name AS category, p.price
FROM products p
JOIN categories cat ON cat.category_id = p.category_id
WHERE p.price > (SELECT AVG(p2.price) FROM products p2
                 WHERE p2.category_id = p.category_id)
ORDER BY p.price ASC;

-- Запрос 3. Заказы, содержащие товары категории "Электроника", по дате заказа
SELECT o.order_id, o.order_date, o.customer_id
FROM orders o
WHERE EXISTS (
    SELECT 1
    FROM order_items oi
    JOIN products p     ON p.product_id = oi.product_id
    JOIN categories cat ON cat.category_id = p.category_id
    WHERE oi.order_id = o.order_id
      AND cat.name = 'Электроника')
ORDER BY o.order_date, o.order_id;

-- Запрос 4. Клиенты без заказов в прошлом году, по алфавиту
SELECT c.customer_id, c.last_name, c.first_name
FROM customers c
WHERE NOT EXISTS (
    SELECT 1 FROM orders o
    WHERE o.customer_id = c.customer_id
      AND o.order_date >= date_trunc('year', CURRENT_DATE) - INTERVAL '1 year'
      AND o.order_date <  date_trunc('year', CURRENT_DATE))
ORDER BY c.last_name, c.first_name;

-- Запрос 5. Продукты, которые ни разу не заказывали, по названию
SELECT p.product_id, p.name, p.price
FROM products p
WHERE NOT EXISTS (
    SELECT 1 FROM order_items oi WHERE oi.product_id = p.product_id)
ORDER BY p.name;
