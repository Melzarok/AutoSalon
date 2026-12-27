USE AutoSalon;
GO

-- 1. Наявність марки і моделі
SELECT name_brand, name_model, name_color, year_made, price, condition, mileage
FROM V_CarFull
WHERE name_brand = N'Toyota' AND name_model = N'RAV4' AND status = 'in_stock'
ORDER BY price;

-- 2. Технічні дані моделі
SELECT DISTINCT name_brand, name_model, body_type, doors, seats,
       engine_type, engine_volume, engine_power
FROM V_CarFull
WHERE name_brand = N'Toyota' AND name_model = N'RAV4';

-- 3. Продані моделі марки за період
EXEC SP_SoldModelsByBrand @brand = N'Toyota', @date_from = '2026-09-01', @date_to = '2026-12-31';

-- 4. Суми по марках і загальна
SELECT CASE WHEN GROUPING(b.name_brand) = 1 THEN N'Разом' ELSE b.name_brand END AS brand,
       COUNT(*)          AS sold_count,
       SUM(s.sale_price) AS total_sum
FROM Sale s
JOIN Car c   ON c.id_car = s.id_car
JOIN Model m ON m.id_model = c.id_model
JOIN Brand b ON b.id_brand = m.id_brand
GROUP BY ROLLUP (b.name_brand)
ORDER BY GROUPING(b.name_brand), total_sum DESC;

-- 5. Клієнти за видом оплати (credit або full)
SELECT cl.last_name, cl.first_name, b.name_brand, m.name_model,
       s.sale_date, s.payment_method, s.sale_price
FROM Sale s
JOIN Client cl ON cl.id_client = s.id_client
JOIN Car c     ON c.id_car = s.id_car
JOIN Model m   ON m.id_model = c.id_model
JOIN Brand b   ON b.id_brand = m.id_brand
WHERE s.payment_type = 'credit'
ORDER BY cl.last_name;

-- 6. Продажі менеджерів
SELECT u.login           AS manager,
       COUNT(*)          AS sold_count,
       SUM(s.sale_price) AS total_sum
FROM Sale s
JOIN AppUser u ON u.id_user = s.id_manager
GROUP BY u.login
ORDER BY total_sum DESC;

-- 7. Скільки авто в наявності по марках
SELECT name_brand, COUNT(*) AS in_stock_count
FROM V_CarFull
WHERE status = 'in_stock'
GROUP BY name_brand
ORDER BY in_stock_count DESC;

-- 8. Місце менеджера і його частка в продажах
SELECT u.login                                   AS manager,
       SUM(s.sale_price)                         AS total_sum,
       RANK() OVER (ORDER BY SUM(s.sale_price) DESC) AS place,
       CAST(100.0 * SUM(s.sale_price) / SUM(SUM(s.sale_price)) OVER () AS numeric(5,1)) AS share_percent
FROM Sale s
JOIN AppUser u ON u.id_user = s.id_manager
GROUP BY u.login
ORDER BY place;

-- 9. Авто дорожчі за середню ціну своєї марки
SELECT v.name_brand, v.name_model, v.name_color, v.price
FROM V_CarFull v
WHERE v.status = 'in_stock'
  AND v.price > (SELECT AVG(v2.price)
                 FROM V_CarFull v2
                 WHERE v2.name_brand = v.name_brand)
ORDER BY v.name_brand, v.price DESC;
