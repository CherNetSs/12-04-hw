-- Задание 1. Магазины с более чем 300 покупателями
WITH store_customer_counts AS (
    SELECT store_id, COUNT(*) AS customer_count
    FROM customer
    GROUP BY store_id
    HAVING COUNT(*) > 300
)
SELECT CONCAT(s.last_name, ' ', s.first_name) AS employee,
       ci.city,
       cc.customer_count
FROM store_customer_counts AS cc
JOIN store AS st ON st.store_id = cc.store_id
JOIN staff AS s ON s.store_id = st.store_id
JOIN address AS a ON a.address_id = st.address_id
JOIN city AS ci ON ci.city_id = a.city_id
ORDER BY st.store_id, s.staff_id;

-- Задание 2. Фильмы длиннее средней продолжительности
SELECT COUNT(*) AS film_count
FROM film
WHERE length > (SELECT AVG(length) FROM film);

-- Задание 3. Месяц с наибольшей суммой платежей
WITH monthly_payments AS (
    SELECT DATE_FORMAT(payment_date, '%Y-%m') AS payment_month,
           SUM(amount) AS total_amount
    FROM payment
    GROUP BY DATE_FORMAT(payment_date, '%Y-%m')
),
monthly_rentals AS (
    SELECT DATE_FORMAT(rental_date, '%Y-%m') AS rental_month,
           COUNT(*) AS rental_count
    FROM rental
    GROUP BY DATE_FORMAT(rental_date, '%Y-%m')
)
SELECT p.payment_month,
       p.total_amount,
       COALESCE(r.rental_count, 0) AS rental_count
FROM monthly_payments AS p
LEFT JOIN monthly_rentals AS r ON r.rental_month = p.payment_month
ORDER BY p.total_amount DESC, p.payment_month
LIMIT 1;

-- Задание 4*. Число продаж и премия каждого сотрудника
SELECT s.staff_id,
       CONCAT(s.last_name, ' ', s.first_name) AS employee,
       COUNT(p.payment_id) AS sales_count,
       CASE
           WHEN COUNT(p.payment_id) > 8000 THEN 'Да'
           ELSE 'Нет'
       END AS `Премия`
FROM staff AS s
LEFT JOIN payment AS p ON p.staff_id = s.staff_id
GROUP BY s.staff_id, s.last_name, s.first_name
ORDER BY sales_count DESC, s.staff_id;

-- Задание 5*. Фильмы, которые ни разу не брали в аренду
SELECT f.film_id, f.title
FROM film AS f
WHERE NOT EXISTS (
    SELECT 1
    FROM inventory AS i
    JOIN rental AS r ON r.inventory_id = i.inventory_id
    WHERE i.film_id = f.film_id
)
ORDER BY f.title, f.film_id;
