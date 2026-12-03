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
