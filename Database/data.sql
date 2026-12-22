-- =====================================================================
-- AutoSalon — тестові дані
-- Запускати цілком (F5) у базі AutoSalon. Скрипт можна запускати повторно:
-- спочатку він очищає таблиці і скидає лічильники IDENTITY, тому id завжди 1, 2, 3...
--
-- Облікові записи (логін / пароль):
--   admin     / admin123    — адміністратор
--   director  / admin123    — керівник (тільки звіти)
--   manager1  / manager123  — менеджер
--   manager2  / manager123  — менеджер
--   m.kravchuk@gmail.com / client123 — клієнт сайту
--   maks.oliinyk@gmail.com / client123 — клієнт сайту
-- =====================================================================
USE AutoSalon;
GO

-- ---------- Очищення (діти раніше батьків) ----------
DELETE FROM Request;
DELETE FROM Sale;
DELETE FROM AppUser;
DELETE FROM Client;
DELETE FROM TechSpec;
-- тригер TR_Car_Delete не дає видаляти продані авто, тому перед очищенням знімаємо статус 'sold'
UPDATE Car SET status = 'in_stock' WHERE status = 'sold';
DELETE FROM Car;
DELETE FROM ModelImage;
DELETE FROM ModelColor;
DELETE FROM Model;
DELETE FROM Color;
DELETE FROM Brand;
DELETE FROM Country;
GO

-- Скинути IDENTITY тільки там, де вже були вставки (інакше перший id стане 0)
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

-- ---------- Довідники ----------
INSERT INTO Country (name_country)
VALUES (N'Японія'), (N'Німеччина'), (N'Чехія'), (N'Південна Корея'), (N'США');
-- 1 Японія, 2 Німеччина, 3 Чехія, 4 Південна Корея, 5 США

INSERT INTO Brand (name_brand)
VALUES (N'Toyota'), (N'BMW'), (N'Skoda'), (N'Hyundai'), (N'Tesla');
-- 1 Toyota, 2 BMW, 3 Skoda, 4 Hyundai, 5 Tesla

INSERT INTO Color (name_color)
VALUES (N'Білий'), (N'Чорний'), (N'Сірий'), (N'Синій'), (N'Червоний'), (N'Сріблястий');
-- 1 Білий, 2 Чорний, 3 Сірий, 4 Синій, 5 Червоний, 6 Сріблястий
GO

-- ---------- Моделі ----------
INSERT INTO Model (id_brand, name_model, description)
VALUES (1, N'RAV4',     N'Компактний кросовер, є гібридна версія'),        -- 1
       (1, N'Camry',    N'Седан бізнес-класу'),                             -- 2
       (2, N'X5',       N'Повнорозмірний кросовер преміум-класу'),          -- 3
       (2, N'3 Series', N'Спортивний седан'),                               -- 4
       (3, N'Octavia',  N'Ліфтбек для сім''ї та роботи'),                   -- 5
       (3, N'Kodiaq',   N'Семимісний кросовер'),                            -- 6
       (4, N'Tucson',   N'Компактний кросовер'),                            -- 7
       (4, N'Elantra',  N'Седан гольф-класу'),                              -- 8
       (5, N'Model 3',  N'Електричний седан'),                              -- 9
       (5, N'Model Y',  N'Електричний кросовер');                           -- 10

-- Кольори, у яких випускається модель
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

-- Фото моделей (шлях відносно папки сайту)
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

-- ---------- Автомобілі ----------
-- Авто 2, 3, 6, 8, 12 будуть продані нижче: вставляємо їх 'in_stock', статус 'sold' поставить тригер TR_Sale_Insert.
-- Очікувані (7, 13, 15) мають дату надходження.
INSERT INTO Car (id_model, id_color, id_country, year_made, price, condition, mileage, status, arrival_date)
VALUES (1,  1, 1, 2026, 1650000, 'new',  0,     'in_stock', NULL),          -- 1  RAV4 білий
       (1,  5, 1, 2026, 1680000, 'new',  0,     'in_stock', NULL),          -- 2  RAV4 червоний (буде продано)
       (2,  2, 1, 2025, 1490000, 'new',  0,     'in_stock', NULL),          -- 3  Camry чорний (буде продано)
       (2,  6, 1, 2021,  980000, 'used', 62000, 'in_stock', NULL),          -- 4  Camry сріблястий
       (3,  2, 2, 2026, 3950000, 'new',  0,     'in_stock', NULL),          -- 5  X5 чорний
       (3,  4, 2, 2022, 2850000, 'used', 48000, 'in_stock', NULL),          -- 6  X5 синій (буде продано)
       (4,  3, 2, 2026, 2350000, 'new',  0,     'expected', '2026-12-20'),  -- 7  3 Series сірий
       (5,  1, 3, 2026, 1150000, 'new',  0,     'in_stock', NULL),          -- 8  Octavia білий (буде продано)
       (5,  6, 3, 2020,  690000, 'used', 95000, 'in_stock', NULL),          -- 9  Octavia сріблястий
       (6,  3, 3, 2026, 1720000, 'new',  0,     'in_stock', NULL),          -- 10 Kodiaq сірий
       (7,  5, 4, 2026, 1390000, 'new',  0,     'in_stock', NULL),          -- 11 Tucson червоний
       (8,  4, 4, 2023,  820000, 'used', 31000, 'in_stock', NULL),          -- 12 Elantra синій (буде продано)
       (9,  1, 5, 2026, 1850000, 'new',  0,     'expected', '2027-01-15'),  -- 13 Model 3 білий
       (10, 2, 5, 2024, 1790000, 'used', 22000, 'in_stock', NULL),          -- 14 Model Y чорний
       (7,  1, 4, 2026, 1420000, 'new',  0,     'expected', '2026-12-28');  -- 15 Tucson білий

-- Технічні дані (по одному набору на кожен автомобіль)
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

-- ---------- Клієнти ----------
-- 1–5 купували авто (паспорт заповнено), 6–8 зареєструвалися на сайті (паспорта ще немає)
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

-- ---------- Користувачі ----------
INSERT INTO AppUser (login, password_hash, role, id_client)
VALUES ('admin',    '$2b$10$WRn4tJgjiZw5qqKdguGi9uR.ECzmsG9AXi29RkdNQFTQVenZyq3eO', 'admin',    NULL),  -- 1
       ('manager1', '$2b$10$syKtPTzSHPChZ0We97qhzOYbmia1HbS7YndSqQMFJ0kTPyq6Pl.ri', 'manager',  NULL),  -- 2
       ('manager2', '$2b$10$syKtPTzSHPChZ0We97qhzOYbmia1HbS7YndSqQMFJ0kTPyq6Pl.ri', 'manager',  NULL),  -- 3
       ('director', '$2b$10$WRn4tJgjiZw5qqKdguGi9uR.ECzmsG9AXi29RkdNQFTQVenZyq3eO', 'director', NULL),  -- 4
       ('m.kravchuk@gmail.com',   '$2b$10$m2B3N/ukjB5Gbrag2C3wr.rHjMoMPbcOTfscY02gnM2KsVIY3ttva', 'client', 6),  -- 5
       ('maks.oliinyk@gmail.com', '$2b$10$m2B3N/ukjB5Gbrag2C3wr.rHjMoMPbcOTfscY02gnM2KsVIY3ttva', 'client', 7);  -- 6
GO

-- ---------- Продажі ----------
-- Різні місяці, обидва способи і види оплати, одна продаж зі знижкою (авто 6: ціна 2 850 000, продано за 2 790 000)
INSERT INTO Sale (id_car, id_client, id_manager, sale_date, delivery, payment_method, payment_type, sale_price)
VALUES (2,  1, 2, '2026-09-14', 0, 'transfer', 'full',   1680000),
       (3,  2, 3, '2026-10-03', 1, 'transfer', 'credit', 1490000),
       (6,  3, 2, '2026-10-21', 0, 'cash',     'full',   2790000),
       (8,  4, 1, '2026-11-08', 1, 'transfer', 'credit', 1150000),
       (12, 5, 3, '2026-11-25', 0, 'cash',     'full',    820000);
GO

-- ---------- Заявки з сайту ----------
INSERT INTO Request (id_user, id_car, request_type, status, created_at, preferred_date, comment)
VALUES (5, 1,  'test_drive', 'done',        '2026-11-20T10:15:00', '2026-11-22', N'Хочу порівняти з Tucson'),
       (5, 11, 'test_drive', 'new',         '2026-12-05T18:40:00', '2026-12-12', NULL),
       (6, 5,  'purchase',   'in_progress', '2026-12-02T12:00:00', NULL,         N'Цікавить кредит'),
       (6, 9,  'test_drive', 'rejected',    '2026-11-28T09:30:00', '2026-11-30', N'Клієнт скасував'),
       (5, 14, 'purchase',   'new',         '2026-12-07T20:05:00', NULL,         NULL);
GO

-- ---------- Перевірка: скільки рядків у кожній таблиці ----------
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
-- Очікується: 5, 5, 6, 10, 33, 10, 15, 15, 8, 6, 5, 5
GO

/* =====================================================================
   НЕГАТИВНІ ПЕРЕВІРКИ — кожна повинна завершитися ПОМИЛКОЮ.
   Виділяй і запускай по одній. Для записки: скріншот помилки = доказ, що обмеження працює.

-- 1. Повторний продаж того самого авто (тригер TR_Sale_Insert: авто вже 'sold')
INSERT INTO Sale (id_car, id_client, id_manager, payment_method, payment_type, sale_price)
VALUES (2, 4, 2, 'cash', 'full', 1000000);

-- 2. Новий автомобіль з пробігом (Ch_Car_NewMileage)
INSERT INTO Car (id_model, id_color, id_country, year_made, price, condition, mileage)
VALUES (1, 1, 1, 2026, 1600000, 'new', 500);

-- 3. Статус «очікується» без дати надходження (Ch_Car_ArrivalDate)
INSERT INTO Car (id_model, id_color, id_country, year_made, price, condition, status)
VALUES (1, 1, 1, 2026, 1600000, 'new', 'expected');

-- 4. Колір, у якому модель не випускається: RAV4 синій (тригер TR_Car_ColorOfModel)
INSERT INTO Car (id_model, id_color, id_country, year_made, price, condition)
VALUES (1, 4, 1, 2026, 1600000, 'new');

-- 5. Email без @ (Ch_Client_email)
INSERT INTO Client (last_name, first_name, phone, email)
VALUES (N'Тест', N'Тест', '+380500000000', 'test.gmail.com');

-- 6. Користувач-клієнт без прив'язки до клієнта (Ch_AppUser_ClientLink)
INSERT INTO AppUser (login, password_hash, role)
VALUES ('test_client', 'hash', 'client');

-- 7. Видалення марки, у якої є моделі (FK_Model_Brand, NO ACTION)
DELETE FROM Brand WHERE id_brand = 1;

-- 8. Продаж оформлює керівник (id_user 4, роль director) — тригер TR_Sale_Insert
INSERT INTO Sale (id_car, id_client, id_manager, payment_method, payment_type, sale_price)
VALUES (1, 1, 4, 'cash', 'full', 1650000);

-- 9. Продаж авто, яке ще не надійшло (авто 7, 'expected') — тригер TR_Sale_Insert
INSERT INTO Sale (id_car, id_client, id_manager, payment_method, payment_type, sale_price)
VALUES (7, 1, 2, 'cash', 'full', 2350000);
