--CREATE DATABASE AutoSalon
--GO
--USE AutoSalon;
--GO

CREATE TABLE Country (
	id_country int IDENTITY(1,1) CONSTRAINT PK_Country PRIMARY KEY,
	name_country nvarchar(50) NOT NULL CONSTRAINT Q_Country_Name UNIQUE 
);
GO

CREATE TABLE Brand(
	id_brand int IDENTITY(1,1) CONSTRAINT PK_Brand PRIMARY KEY,
	name_brand nvarchar(50) NOT NULL CONSTRAINT Q_Brand_Name UNIQUE
);
GO

CREATE TABLE Color(
	id_color int IDENTITY(1,1) CONSTRAINT PK_Color PRIMARY KEY,
	name_color nvarchar(30) NOT NULL CONSTRAINT Q_Color_Name UNIQUE
);
GO

CREATE TABLE Model(
	id_model int IDENTITY (1,1) CONSTRAINT PK_Model PRIMARY KEY,
	id_brand int NOT NULL CONSTRAINT FK_Model_Brand REFERENCES Brand(id_brand),
	name_model nvarchar(50) NOT NULL,
	description nvarchar(MAX),

	CONSTRAINT Q_Model_name_Id_brand UNIQUE (name_model, id_brand)
);
GO

CREATE TABLE ModelColor(
	id_model int NOT NULL CONSTRAINT FK_ModelColor_Model REFERENCES Model(id_model) ON DELETE CASCADE,
	id_color int NOT NULL CONSTRAINT FK_ModelColor_Color REFERENCES Color(id_color),
	
	CONSTRAINT PK_ModelColor PRIMARY KEY(id_model, id_color)

);
GO

CREATE TABLE ModelImage(
	id_image int IDENTITY(1,1) CONSTRAINT PK_ModelImage PRIMARY KEY,
	id_model int NOT NULL CONSTRAINT FK_ModelImage_Model REFERENCES Model(id_model) ON DELETE CASCADE,
	image_path varchar(255) NOT NULL
);
GO

CREATE TABLE Car(
	id_car int IDENTITY(1,1) CONSTRAINT PK_Car PRIMARY KEY,
	id_model int NOT NULL CONSTRAINT FK_Car_Model REFERENCES Model(id_model),
	id_color int NOT NULL CONSTRAINT FK_Car_Color REFERENCES Color(id_color),
	id_country int NOT NULL CONSTRAINT FK_Car_Country REFERENCES Country(id_country),
	year_made smallint NOT NULL CONSTRAINT Ch_Car_year CHECK(year_made BETWEEN 1990 AND 2100),
	price numeric(12,2) NOT NULL CONSTRAINT Ch_Car_price CHECK(price > 0),
	condition varchar(10) NOT NULL CONSTRAINT Ch_Car_condition CHECK(condition IN('new', 'used')),
	mileage int NOT NULL CONSTRAINT Def_Car_mileage DEFAULT 0 CONSTRAINT Ch_Car_mileage CHECK (mileage >=0),
	status varchar(10) NOT NULL CONSTRAINT Def_Car_status DEFAULT 'in_stock' CONSTRAINT Ch_Car_status CHECK(status IN('in_stock', 'expected', 'sold')),
	arrival_date date,

	CONSTRAINT Ch_Car_NewMileage CHECK (condition = 'used' OR mileage = 0),
	CONSTRAINT Ch_Car_ArrivalDate CHECK ((status = 'expected' AND arrival_date IS NOT NULL)
										OR (status <> 'expected' AND arrival_date IS NULL))

);
GO

CREATE TABLE TechSpec(
	id_car int CONSTRAINT PK_TechSpec PRIMARY KEY CONSTRAINT FK_TechSpec_Car REFERENCES Car(id_car) ON DELETE CASCADE,
	body_type nvarchar(30) NOT NULL,
	doors tinyint NOT NULL CONSTRAINT Ch_TechSpec_doors CHECK (doors BETWEEN 2 AND 5),
    seats tinyint NOT NULL CONSTRAINT Ch_TechSpec_seats CHECK (seats BETWEEN 1 AND 9),
    engine_type nvarchar(20) NOT NULL,
    engine_position nvarchar(20) NOT NULL,
    engine_volume numeric(3,1) CONSTRAINT Ch_TechSpec_engine_volume CHECK (engine_volume > 0),
    engine_power int NOT NULL CONSTRAINT Ch_TechSpec_engine_power CHECK (engine_power > 0)
);
GO

CREATE TABLE Client(
	id_client int IDENTITY(1,1) CONSTRAINT PK_Client PRIMARY KEY,
    last_name nvarchar(50) NOT NULL,
    first_name nvarchar(50) NOT NULL,
    middle_name nvarchar(50),
    passport_series nchar(2),
    passport_number varchar(9),
    address nvarchar(150),
    phone varchar(13) NOT NULL,
    email varchar(100) NOT NULL CONSTRAINT Q_Client_email UNIQUE CONSTRAINT Ch_Client_email CHECK (email LIKE '%@%')
);
GO

CREATE TABLE AppUser(
	id_user int IDENTITY(1,1) CONSTRAINT PK_AppUser PRIMARY KEY,
	login varchar(100) NOT NULL CONSTRAINT Q_AppUser_login UNIQUE,
	password_hash varchar(60) NOT NULL,
	role varchar(10) NOT NULL CONSTRAINT Def_AppUser_role DEFAULT 'client' CONSTRAINT Ch_AppUser_role CHECK(role IN('client', 'manager', 'director', 'admin')),
	id_client int NULL CONSTRAINT FK_AppUser_Client REFERENCES Client(id_client),
	is_active bit NOT NULL CONSTRAINT Def_AppUser_is_active DEFAULT 1,  -- 0 = заблоковано (звільнений співробітник)

	CONSTRAINT Ch_AppUser_ClientLink CHECK (role IN('manager', 'director', 'admin') OR id_client IS NOT NULL)
);
GO

CREATE TABLE Sale(
	id_sale int IDENTITY(1,1) CONSTRAINT PK_Sale PRIMARY KEY,
    id_car int NOT NULL CONSTRAINT Q_Sale_id_car UNIQUE CONSTRAINT FK_Sale_Car REFERENCES Car(id_car),
    id_client int NOT NULL CONSTRAINT FK_Sale_Client REFERENCES Client(id_client),
    id_manager int NOT NULL CONSTRAINT FK_Sale_Manager REFERENCES AppUser(id_user),
    sale_date date NOT NULL CONSTRAINT Def_Sale_date DEFAULT GETDATE(),
    delivery bit NOT NULL CONSTRAINT Def_Sale_delivery DEFAULT 0,
    payment_method varchar(10) NOT NULL CONSTRAINT Ch_Sale_payment_method CHECK (payment_method IN('transfer','cash')),
    payment_type varchar(10) NOT NULL CONSTRAINT Ch_Sale_payment_type CHECK (payment_type IN ('credit','full')),
    sale_price numeric(12,2) NOT NULL CONSTRAINT Ch_Sale_price CHECK (sale_price > 0)
);
GO

CREATE TABLE Request(
	id_request int IDENTITY(1,1) CONSTRAINT PK_Request PRIMARY KEY,
	id_user int NOT NULL CONSTRAINT FK_Request_AppUser REFERENCES AppUser(id_user),
	id_car int NOT NULL CONSTRAINT FK_Request_Car REFERENCES Car(id_car),
	request_type varchar(15) NOT NULL CONSTRAINT Ch_Request_type CHECK (request_type IN('test_drive', 'purchase')),
	status varchar(15) NOT NULL CONSTRAINT Def_Request_status DEFAULT 'new' CONSTRAINT Ch_Request_status CHECK (status IN('new','in_progress','done','rejected')),
	created_at datetime2 NOT NULL CONSTRAINT Def_Request_created_at DEFAULT SYSDATETIME(),
	preferred_date date,
	comment nvarchar(500)
);
GO

CREATE UNIQUE INDEX Q_Client_Passport ON Client (passport_series, passport_number) WHERE passport_number IS NOT NULL;
CREATE UNIQUE INDEX Q_AppUser_Client  ON AppUser (id_client) WHERE id_client IS NOT NULL;
GO

-- Триггер: цвет авто должен быть одним из допустимых цветов его модели (пара есть в ModelColor).
-- FK_Car_Color проверяет только, что цвет есть в Color, поэтому нужна отдельная проверка.
CREATE TRIGGER TR_Car_ColorOfModel ON Car
AFTER INSERT, UPDATE
AS
BEGIN
	SET NOCOUNT ON;

	IF EXISTS (SELECT 1
	           FROM inserted i
	           WHERE NOT EXISTS (SELECT 1
	                             FROM ModelColor mc
	                             WHERE mc.id_model = i.id_model AND mc.id_color = i.id_color))
	BEGIN
		ROLLBACK TRANSACTION;
		THROW 50001, N'Колір автомобіля не входить до допустимих кольорів його моделі (ModelColor).', 1;
	END
END;
GO


-- Тригер на продаж: продати можна лише авто «у наявності»; оформлює лише менеджер або адміністратор;
-- після продажу авто автоматично отримує статус 'sold'.
CREATE TRIGGER TR_Sale_Insert ON Sale
AFTER INSERT
AS
BEGIN
	SET NOCOUNT ON;

	IF EXISTS (SELECT 1 FROM inserted i JOIN Car c ON c.id_car = i.id_car
	           WHERE c.status <> 'in_stock')
	BEGIN
		ROLLBACK TRANSACTION;
		THROW 50002, N'Автомобіль недоступний для продажу (уже проданий або ще не надійшов).', 1;
	END

	IF EXISTS (SELECT 1 FROM inserted i JOIN AppUser u ON u.id_user = i.id_manager
	           WHERE u.role NOT IN ('manager', 'admin'))
	BEGIN
		ROLLBACK TRANSACTION;
		THROW 50003, N'Продаж може оформити лише менеджер або адміністратор.', 1;
	END

	UPDATE Car
	SET status = 'sold'
	WHERE id_car IN (SELECT id_car FROM inserted);
END;
GO