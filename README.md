# Домашнее задание к занятию «SQL. Часть 2»

**Чернецов Артем**

Запросы выполнены в существующей базе Sakila на MySQL 8.0.46 под `sys_temp` с включённым `ONLY_FULL_GROUP_BY`. [Все пять запросов в одном файле](sql/all-tasks.sql).

## Задание 1

Найти магазин с более чем 300 закреплёнными покупателями. Вывести фамилию и имя сотрудника, город магазина и число покупателей.

```sql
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
```

Сначала считаю всех покупателей отдельно для каждого магазина. Затем соединяю готовые суммы с сотрудниками, адресами и городами. Если у магазина несколько сотрудников, каждый получит одно и то же правильное число покупателей. Результат — магазин №1, **Hillyer Mike**, **Lethbridge**, **326 покупателей**.

[SQL-файл](sql/01-store-customers.sql)

![Результат задания 1](img/01-store-customers.png)

## Задание 2

Посчитать фильмы, длительность которых строго больше средней длительности всех фильмов.

```sql
SELECT COUNT(*) AS film_count
FROM film
WHERE length > (SELECT AVG(length) FROM film);
```

Подзапрос находит среднюю длительность. Отдельная проверка `SELECT AVG(length) FROM film` дала **115,2720 мин**. Условие `>` прошло для **489 фильмов**.

[SQL-файл](sql/02-films-above-average.sql)

![Результат задания 2](img/02-films-above-average.png)

## Задание 3

Определить месяц с наибольшей суммой платежей и посчитать аренды за этот месяц.

```sql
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
```

Сумму платежей считаю по `payment_date`, а аренды — по `rental_date`. Каждая таблица агрегируется отдельно по году и месяцу, после чего месячные итоги соединяются. Это сохраняет суммы и учитывает аренды по дате их совершения. Максимум за **июль 2005 года** составил **28 368,91** при **6709 арендах**. Отдельная проверка по диапазону дат дала то же количество. Число уникальных аренд, связанных с платежами за июль, также равно **6709**.

[SQL-файл](sql/03-top-payment-month.sql)

![Результат задания 3](img/03-top-payment-month.png)

## Задание 4*

Посчитать продажи каждого сотрудника. Премия полагается, если продаж строго больше 8000. Одна продажа соответствует одному платежу.

```sql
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
```

Начинаю с `staff` и присоединяю платежи через `LEFT JOIN`. `COUNT(payment_id)` вернул бы ноль для сотрудника без платежей. `CASE` присваивает премию по порогу. Сумма продаж обоих сотрудников совпала с числом платежей — **16044**.

| Сотрудник | Продажи | Премия |
| --- | ---: | --- |
| Hillyer Mike | 8054 | Да |
| Stephens Jon | 7990 | Нет |

[SQL-файл](sql/04-staff-bonus.sql)

![Результат задания 4](img/04-staff-bonus.png)

## Задание 5*

Найти фильмы, у которых ни один экземпляр ни разу не был арендован. Включить фильмы, для которых в инвентаре нет экземпляров.

```sql
SELECT f.film_id, f.title
FROM film AS f
WHERE NOT EXISTS (
    SELECT 1
    FROM inventory AS i
    JOIN rental AS r ON r.inventory_id = i.inventory_id
    WHERE i.film_id = f.film_id
)
ORDER BY f.title, f.film_id;
```

Подзапрос проверяет аренды по всем экземплярам фильма. `NOT EXISTS` оставляет фильм только при отсутствии любой такой аренды. Получено **42 фильма**. Проверка через `LEFT JOIN`, `GROUP BY` и `HAVING COUNT(rental_id) = 0` вернула тот же список. Для всех 42 фильмов экземпляров в `inventory` нет. На снимке показано начало результата.

[SQL-файл](sql/05-never-rented-films.sql)

![Результат задания 5](img/05-never-rented-films.png)
