-- перед вставкою очищає всі таблиці
-- паролі: admin, director - admin123; менеджери - manager123; клієнти - client123
USE AutoSalon;
GO

DELETE FROM Request;
DELETE FROM Sale;
DELETE FROM AppUser;
DELETE FROM Client;
DELETE FROM TechSpec;
-- знімаємо sold, інакше тригер TR_Car_Delete не дасть видалити
UPDATE Car SET status = 'in_stock' WHERE status = 'sold';
DELETE FROM Car;
DELETE FROM ModelImage;
DELETE FROM ModelColor;
DELETE FROM Model;
DELETE FROM Color;
DELETE FROM Brand;
DELETE FROM Country;
GO

-- щоб id знову починалися з 1
DECLARE @t sysname;
DECLARE c CURSOR FOR
    SELECT OBJECT_NAME(object_id) FROM sys.identity_columns
    WHERE OBJECT_NAME(object_id) IN ('Country','Brand','Color','Model','ModelImage','Car','Client','AppUser','Sale','Request')
      AND last_value IS NOT NULL;
OPEN c;
FETCH NEXT FROM c INTO @t;
WHILE @@FETCH_STATUS = 0
BEGIN
    EXEC (N'DBCC CHECKIDENT (''' + @t + N''', RESEED, 0) WITH NO_INFOMSGS;');
    FETCH NEXT FROM c INTO @t;
END
CLOSE c; DEALLOCATE c;
GO

INSERT INTO Country (name_country)
VALUES (N'Японія'), (N'Німеччина'), (N'Чехія'), (N'Південна Корея'), (N'США');

INSERT INTO Brand (name_brand)
VALUES (N'Toyota'), (N'BMW'), (N'Skoda'), (N'Hyundai'), (N'Tesla');

INSERT INTO Color (name_color)
VALUES (N'Білий'), (N'Чорний'), (N'Сірий'), (N'Синій'), (N'Червоний'), (N'Сріблястий');
GO

INSERT INTO Model (id_brand, name_model, description)
VALUES (1, N'RAV4',     N'Компактний кросовер, є гібридна версія'),
       (1, N'Camry',    N'Седан бізнес-класу'),
       (2, N'X5',       N'Повнорозмірний кросовер преміум-класу'),
       (2, N'3 Series', N'Спортивний седан'),
       (3, N'Octavia',  N'Ліфтбек для сім''ї та роботи'),
       (3, N'Kodiaq',   N'Семимісний кросовер'),
       (4, N'Tucson',   N'Компактний кросовер'),
       (4, N'Elantra',  N'Седан гольф-класу'),
       (5, N'Model 3',  N'Електричний седан'),
       (5, N'Model Y',  N'Електричний кросовер');

INSERT INTO ModelColor (id_model, id_color)
VALUES (1, 1), (1, 2), (1, 3), (1, 5),
       (2, 1), (2, 2), (2, 6),
       (3, 1), (3, 2), (3, 4),
       (4, 1), (4, 2), (4, 3), (4, 4),
       (5, 1), (5, 3), (5, 4), (5, 6),
       (6, 1), (6, 2), (6, 3),
       (7, 1), (7, 3), (7, 5),
       (8, 1), (8, 4), (8, 6),
       (9, 1), (9, 2), (9, 5),
       (10, 1), (10, 2), (10, 3);

INSERT INTO ModelImage (id_model, image_path)
VALUES (1, 'image/models/toyota-rav4.jpg'),
       (2, 'image/models/toyota-camry.jpg'),
       (3, 'image/models/bmw-x5.jpg'),
       (4, 'image/models/bmw-3-series.jpg'),
       (5, 'image/models/skoda-octavia.jpg'),
       (6, 'image/models/skoda-kodiaq.jpg'),
       (7, 'image/models/hyundai-tucson.jpg'),
       (8, 'image/models/hyundai-elantra.jpg'),
       (9, 'image/models/tesla-model-3.jpg'),
       (10, 'image/models/tesla-model-y.jpg');
GO

-- 2, 3, 6, 8, 12 продаються нижче, статус sold поставить тригер
INSERT INTO Car (id_model, id_color, id_country, year_made, price, condition, mileage, status, arrival_date)
VALUES (1,  1, 1, 2026, 1650000, 'new',  0,     'in_stock', NULL),
       (1,  5, 1, 2026, 1680000, 'new',  0,     'in_stock', NULL),
       (2,  2, 1, 2025, 1490000, 'new',  0,     'in_stock', NULL),
       (2,  6, 1, 2021,  980000, 'used', 62000, 'in_stock', NULL),
       (3,  2, 2, 2026, 3950000, 'new',  0,     'in_stock', NULL),
       (3,  4, 2, 2022, 2850000, 'used', 48000, 'in_stock', NULL),
       (4,  3, 2, 2026, 2350000, 'new',  0,     'expected', '2027-02-10'),
       (5,  1, 3, 2026, 1150000, 'new',  0,     'in_stock', NULL),
       (5,  6, 3, 2020,  690000, 'used', 95000, 'in_stock', NULL),
       (6,  3, 3, 2026, 1720000, 'new',  0,     'in_stock', NULL),
       (7,  5, 4, 2026, 1390000, 'new',  0,     'in_stock', NULL),
       (8,  4, 4, 2023,  820000, 'used', 31000, 'in_stock', NULL),
       (9,  1, 5, 2026, 1850000, 'new',  0,     'expected', '2027-03-01'),
       (10, 2, 5, 2024, 1790000, 'used', 22000, 'in_stock', NULL),
       (7,  1, 4, 2026, 1420000, 'new',  0,     'expected', '2027-02-20');

INSERT INTO TechSpec (id_car, body_type, doors, seats, engine_type, engine_position, engine_volume, engine_power)
VALUES (1,  N'кросовер', 5, 5, N'гібрид',  N'спереду', 2.5, 222),
       (2,  N'кросовер', 5, 5, N'гібрид',  N'спереду', 2.5, 222),
       (3,  N'седан',    4, 5, N'бензин',  N'спереду', 2.5, 203),
       (4,  N'седан',    4, 5, N'бензин',  N'спереду', 2.5, 181),
       (5,  N'кросовер', 5, 5, N'дизель',  N'спереду', 3.0, 286),
       (6,  N'кросовер', 5, 5, N'дизель',  N'спереду', 3.0, 265),
       (7,  N'седан',    4, 5, N'бензин',  N'спереду', 2.0, 184),
       (8,  N'ліфтбек',  5, 5, N'бензин',  N'спереду', 1.5, 150),
       (9,  N'ліфтбек',  5, 5, N'бензин',  N'спереду', 1.4, 150),
       (10, N'кросовер', 5, 7, N'дизель',  N'спереду', 2.0, 193),
       (11, N'кросовер', 5, 5, N'бензин',  N'спереду', 1.6, 180),
       (12, N'седан',    4, 5, N'бензин',  N'спереду', 2.0, 149),
       (13, N'седан',    4, 5, N'електро', N'ззаду',   NULL, 283),
       (14, N'кросовер', 5, 5, N'електро', N'ззаду',   NULL, 299),
       (15, N'кросовер', 5, 5, N'бензин',  N'спереду', 1.6, 180);
GO

-- 6-8 зареєструвалися на сайті, паспорта ще немає
INSERT INTO Client (last_name, first_name, middle_name, passport_series, passport_number, address, phone, email)
VALUES (N'Шевченко',  N'Андрій', N'Петрович',      N'МК', '123456', N'м. Харків, вул. Сумська, 12, кв. 5',                 '+380501112233', 'a.shevchenko@gmail.com'),
       (N'Коваленко', N'Олена',  N'Ігорівна',      N'АА', '654321', N'м. Харків, просп. Науки, 40, кв. 17',                '+380672223344', 'o.kovalenko@ukr.net'),
       (N'Бондаренко',N'Сергій', N'Васильович',    N'ВС', '345678', N'м. Полтава, вул. Соборності, 8',                     '+380933334455', 's.bondarenko@gmail.com'),
       (N'Мельник',   N'Ірина',  N'Олександрівна', N'КН', '908172', N'м. Харків, вул. Григорія Сковороди, 55, кв. 3',     '+380504445566', 'i.melnyk@gmail.com'),
       (N'Ткаченко',  N'Дмитро', N'Юрійович',      N'МН', '556677', N'м. Суми, вул. Харківська, 21',                       '+380965556677', 'd.tkachenko@ukr.net'),
       (N'Кравчук',   N'Марія',  N'Сергіївна',     NULL,  NULL,     NULL,                                                  '+380636667788', 'm.kravchuk@gmail.com'),
       (N'Олійник',   N'Максим', NULL,             NULL,  NULL,     NULL,                                                  '+380507778899', 'maks.oliinyk@gmail.com'),
       (N'Лисенко',   N'Тарас',  N'Миколайович',   NULL,  NULL,     N'м. Харків',                                          '+380978889900', 't.lysenko@gmail.com');
GO

INSERT INTO AppUser (login, password_hash, role, id_client)
VALUES ('admin',    '$2b$10$WRn4tJgjiZw5qqKdguGi9uR.ECzmsG9AXi29RkdNQFTQVenZyq3eO', 'admin',    NULL),
       ('manager1', '$2b$10$syKtPTzSHPChZ0We97qhzOYbmia1HbS7YndSqQMFJ0kTPyq6Pl.ri', 'manager',  NULL),
       ('manager2', '$2b$10$syKtPTzSHPChZ0We97qhzOYbmia1HbS7YndSqQMFJ0kTPyq6Pl.ri', 'manager',  NULL),
       ('director', '$2b$10$WRn4tJgjiZw5qqKdguGi9uR.ECzmsG9AXi29RkdNQFTQVenZyq3eO', 'director', NULL),
       ('m.kravchuk@gmail.com',   '$2b$10$m2B3N/ukjB5Gbrag2C3wr.rHjMoMPbcOTfscY02gnM2KsVIY3ttva', 'client', 6),
       ('maks.oliinyk@gmail.com', '$2b$10$m2B3N/ukjB5Gbrag2C3wr.rHjMoMPbcOTfscY02gnM2KsVIY3ttva', 'client', 7);
GO

INSERT INTO Sale (id_car, id_client, id_manager, sale_date, delivery, payment_method, payment_type, sale_price)
VALUES (2,  1, 2, '2026-09-14', 0, 'transfer', 'full',   1680000),
       (3,  2, 3, '2026-10-03', 1, 'transfer', 'credit', 1490000),
       (6,  3, 2, '2026-10-21', 0, 'cash',     'full',   2790000),
       (8,  4, 1, '2026-11-08', 1, 'transfer', 'credit', 1150000),
       (12, 5, 3, '2026-11-25', 0, 'cash',     'full',    820000);
GO

INSERT INTO Request (id_user, id_car, request_type, status, created_at, preferred_date, comment)
VALUES (5, 1,  'test_drive', 'done',        '2026-11-20T10:15:00', '2026-11-22', N'Хочу порівняти з Tucson'),
       (5, 11, 'test_drive', 'new',         '2026-12-05T18:40:00', '2026-12-12', NULL),
       (6, 5,  'purchase',   'in_progress', '2026-12-02T12:00:00', NULL,         N'Цікавить кредит'),
       (6, 9,  'test_drive', 'rejected',    '2026-11-28T09:30:00', '2026-11-30', N'Клієнт скасував'),
       (5, 14, 'purchase',   'new',         '2026-12-07T20:05:00', NULL,         NULL);
GO

SELECT 'Country' AS tbl, COUNT(*) AS cnt FROM Country UNION ALL
SELECT 'Brand',      COUNT(*) FROM Brand      UNION ALL
SELECT 'Color',      COUNT(*) FROM Color      UNION ALL
SELECT 'Model',      COUNT(*) FROM Model      UNION ALL
SELECT 'ModelColor', COUNT(*) FROM ModelColor UNION ALL
SELECT 'ModelImage', COUNT(*) FROM ModelImage UNION ALL
SELECT 'Car',        COUNT(*) FROM Car        UNION ALL
SELECT 'TechSpec',   COUNT(*) FROM TechSpec   UNION ALL
SELECT 'Client',     COUNT(*) FROM Client     UNION ALL
SELECT 'AppUser',    COUNT(*) FROM AppUser    UNION ALL
SELECT 'Sale',       COUNT(*) FROM Sale       UNION ALL
SELECT 'Request',    COUNT(*) FROM Request;
GO

--SELECT * FROM Client

/* перевірка обмежень: кожен запит має дати помилку

-- 1. авто вже продане
INSERT INTO Sale (id_car, id_client, id_manager, payment_method, payment_type, sale_price)
VALUES (2, 4, 2, 'cash', 'full', 1000000);

-- 2. нове авто з пробігом
INSERT INTO Car (id_model, id_color, id_country, year_made, price, condition, mileage)
VALUES (1, 1, 1, 2026, 1600000, 'new', 500);

-- 3. очікується, але без дати
INSERT INTO Car (id_model, id_color, id_country, year_made, price, condition, status)
VALUES (1, 1, 1, 2026, 1600000, 'new', 'expected');

-- 4. RAV4 не буває синім
INSERT INTO Car (id_model, id_color, id_country, year_made, price, condition)
VALUES (1, 4, 1, 2026, 1600000, 'new');

-- 5. email без @
INSERT INTO Client (last_name, first_name, phone, email)
VALUES (N'Тест', N'Тест', '+380500000000', 'test.gmail.com');

-- 6. клієнт без id_client
INSERT INTO AppUser (login, password_hash, role)
VALUES ('test_client', 'hash', 'client');

-- 7. у марки є моделі
DELETE FROM Brand WHERE id_brand = 1;

-- 8. керівник не може продавати
INSERT INTO Sale (id_car, id_client, id_manager, payment_method, payment_type, sale_price)
VALUES (1, 1, 4, 'cash', 'full', 1650000);

-- 9. авто ще не надійшло
INSERT INTO Sale (id_car, id_client, id_manager, payment_method, payment_type, sale_price)
VALUES (7, 1, 2, 'cash', 'full', 2350000);
*/
