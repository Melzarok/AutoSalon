/* =====================================================================
   AutoSalon — запити курсової роботи.
   Виконувати після schema.sql, data.sql та objects.sql.
   Кожен запит виділяється і запускається окремо.
   ===================================================================== */
USE AutoSalon;
GO

-- 1. Наявність автомобілів заданої марки та моделі
SELECT name_brand, name_model, name_color, year_made, price, condition, mileage
FROM V_CarFull
WHERE name_brand = N'Toyota' AND name_model = N'RAV4' AND status = 'in_stock'
ORDER BY price;

-- 2. Технічні дані моделі
SELECT DISTINCT name_brand, name_model, body_type, doors, seats,
       engine_type, engine_volume, engine_power
FROM V_CarFull
WHERE name_brand = N'Toyota' AND name_model = N'RAV4';

-- 3. Продані моделі заданої марки за період (збережена процедура)
EXEC SP_SoldModelsByBrand @brand = N'Toyota', @date_from = '2026-09-01', @date_to = '2026-12-31';

-- 4. Суми продажів за марками та загальна сума
SELECT CASE WHEN GROUPING(b.name_brand) = 1 THEN N'Разом' ELSE b.name_brand END AS brand,
       COUNT(*)          AS sold_count,
       SUM(s.sale_price) AS total_sum
FROM Sale s
JOIN Car c   ON c.id_car = s.id_car
JOIN Model m ON m.id_model = c.id_model
JOIN Brand b ON b.id_brand = m.id_brand
GROUP BY ROLLUP (b.name_brand)
ORDER BY GROUPING(b.name_brand), total_sum DESC;

-- 5. Клієнти та автомобілі за видом оплати ('credit' або 'full')
SELECT cl.last_name, cl.first_name, b.name_brand, m.name_model,
       s.sale_date, s.payment_method, s.sale_price
FROM Sale s
JOIN Client cl ON cl.id_client = s.id_client
JOIN Car c     ON c.id_car = s.id_car
JOIN Model m   ON m.id_model = c.id_model
JOIN Brand b   ON b.id_brand = m.id_brand
WHERE s.payment_type = 'credit'
ORDER BY cl.last_name;

-- 6. Продажі кожного менеджера
SELECT u.login           AS manager,
       COUNT(*)          AS sold_count,
       SUM(s.sale_price) AS total_sum
FROM Sale s
JOIN AppUser u ON u.id_user = s.id_manager
GROUP BY u.login
ORDER BY total_sum DESC;

-- 7. Кількість автомобілів у наявності за марками
SELECT name_brand, COUNT(*) AS in_stock_count
FROM V_CarFull
WHERE status = 'in_stock'
GROUP BY name_brand
ORDER BY in_stock_count DESC;

-- 8. Середня, мінімальна та максимальна ціна автомобілів у наявності
SELECT CAST(AVG(price) AS numeric(12,2)) AS avg_price,
       MIN(price) AS min_price,
       MAX(price) AS max_price
FROM Car
WHERE status = 'in_stock';

-- 9. Продажі за способом і видом оплати
SELECT payment_method, payment_type,
       COUNT(*)        AS sold_count,
       SUM(sale_price) AS total_sum
FROM Sale
GROUP BY payment_method, payment_type
ORDER BY payment_method, payment_type;
