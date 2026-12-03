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
