-- запускати після schema.sql і data.sql
USE AutoSalon;
GO

CREATE OR ALTER VIEW V_CarFull
AS
SELECT
	c.id_car,
	b.name_brand,
	m.name_model,
	cl.name_color,
	co.name_country,
	c.year_made,
	c.price,
	c.condition,
	c.mileage,
	c.status,
	c.arrival_date,
	t.body_type,
	t.doors,
	t.seats,
	t.engine_type,
	t.engine_volume,
	t.engine_power
FROM Car c
JOIN Model   m  ON m.id_model    = c.id_model
JOIN Brand   b  ON b.id_brand    = m.id_brand
JOIN Color   cl ON cl.id_color   = c.id_color
JOIN Country co ON co.id_country = c.id_country
LEFT JOIN TechSpec t ON t.id_car = c.id_car;
GO

-- продані моделі марки, без дат рахує за весь час
CREATE OR ALTER PROCEDURE SP_SoldModelsByBrand
	@brand     nvarchar(50),
	@date_from date = NULL,
	@date_to   date = NULL
AS
BEGIN
	SET NOCOUNT ON;

	SELECT
		m.name_model        AS model,
		COUNT(*)            AS sold_count,
		SUM(s.sale_price)   AS total_sum,
		MIN(s.sale_date)    AS first_sale,
		MAX(s.sale_date)    AS last_sale
	FROM Sale s
	JOIN Car   c ON c.id_car   = s.id_car
	JOIN Model m ON m.id_model = c.id_model
	JOIN Brand b ON b.id_brand = m.id_brand
	WHERE b.name_brand = @brand
	  AND (@date_from IS NULL OR s.sale_date >= @date_from)
	  AND (@date_to   IS NULL OR s.sale_date <= @date_to)
	GROUP BY m.name_model
	ORDER BY sold_count DESC, m.name_model;
END;
GO

-- оформлення продажу, статус авто змінює тригер TR_Sale_Insert
CREATE OR ALTER PROCEDURE SP_MakeSale
	@id_car         int,
	@id_client      int,
	@id_manager     int,
	@payment_method varchar(10),
	@payment_type   varchar(10),
	@sale_price     numeric(12,2),
	@delivery       bit  = 0,
	@sale_date      date = NULL,
	@id_sale        int OUTPUT
AS
BEGIN
	SET NOCOUNT ON;

	BEGIN TRY
		BEGIN TRANSACTION;

		IF NOT EXISTS (SELECT 1 FROM Client
		               WHERE id_client = @id_client AND passport_number IS NOT NULL)
			THROW 50005, N'Продаж неможливий: у клієнта не вказано паспорт.', 1;

		INSERT INTO Sale (id_car, id_client, id_manager, sale_date, delivery,
		                  payment_method, payment_type, sale_price)
		VALUES (@id_car, @id_client, @id_manager, ISNULL(@sale_date, CAST(GETDATE() AS date)),
		        @delivery, @payment_method, @payment_type, @sale_price);

		SET @id_sale = SCOPE_IDENTITY();

		COMMIT TRANSACTION;
	END TRY
	BEGIN CATCH
		-- тригер міг уже зробити ROLLBACK сам
		IF @@TRANCOUNT > 0
			ROLLBACK TRANSACTION;
		THROW;
	END CATCH
END;
GO

-- продані авто видаляти не можна
CREATE OR ALTER TRIGGER TR_Car_Delete ON Car
INSTEAD OF DELETE
AS
BEGIN
	SET NOCOUNT ON;

	IF EXISTS (SELECT 1 FROM deleted WHERE status = 'sold')
		THROW 50004, N'Проданий автомобіль видаляти не можна: він входить до історії продажів.', 1;

	DELETE FROM Car
	WHERE id_car IN (SELECT id_car FROM deleted);
END;
GO

-- для зовнішніх ключів SQL Server індекси сам не створює
CREATE INDEX IX_Model_id_brand     ON Model (id_brand);
CREATE INDEX IX_ModelImage_id_model ON ModelImage (id_model);
CREATE INDEX IX_Car_id_model       ON Car (id_model);
CREATE INDEX IX_Car_id_color       ON Car (id_color);
CREATE INDEX IX_Car_id_country     ON Car (id_country);
CREATE INDEX IX_Car_status         ON Car (status);
CREATE INDEX IX_Sale_id_client     ON Sale (id_client);
CREATE INDEX IX_Sale_id_manager    ON Sale (id_manager);
CREATE INDEX IX_Sale_sale_date     ON Sale (sale_date);
CREATE INDEX IX_Request_id_user    ON Request (id_user);
CREATE INDEX IX_Request_id_car     ON Request (id_car);
GO
