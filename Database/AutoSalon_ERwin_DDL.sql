-- =====================================================================
-- AutoSalon — скрипт, згенерований ERwin (Forward Engineer, фізична модель, SQL Server 2005)
-- Лабораторна робота №3, крок 6: виконується в окремій базі AutoSalonERwin.
-- Зміни після генерації: імена ключів XPK<таблиця> -> PK_<таблиця>, R_<n> -> FK_<дочірня>_<батьківська>;
-- прибрано вбудовані тригери ERwin (посилальну цілісність забезпечують FOREIGN KEY).
-- =====================================================================
IF DB_ID('AutoSalonERwin') IS NULL
    CREATE DATABASE AutoSalonERwin;
GO
USE AutoSalonERwin;
GO

CREATE TABLE AppUser
( 
	id_user              integer  NOT NULL ,
	login                varchar(100)  NULL ,
	password_hash        varchar(60)  NULL ,
	role                 varchar(10)  NULL ,
	id_client            integer  NULL 
)
GO

ALTER TABLE AppUser
	ADD CONSTRAINT PK_AppUser PRIMARY KEY  CLUSTERED (id_user ASC)
GO

CREATE TABLE Brand
( 
	id_brand             integer  NOT NULL ,
	name_brand           nvarchar(50)  NULL 
)
GO

ALTER TABLE Brand
	ADD CONSTRAINT PK_Brand PRIMARY KEY  CLUSTERED (id_brand ASC)
GO

CREATE TABLE Car
( 
	id_car               integer  NOT NULL ,
	condition            varchar(10)  NULL ,
	status               varchar(10)  NULL ,
	id_country           integer  NOT NULL ,
	id_model             integer  NOT NULL ,
	id_color             integer  NOT NULL ,
	year_made            smallint  NULL ,
	price                numeric(12,2)  NULL ,
	mileage              int  NULL ,
	arrival_date         datetime  NULL 
)
GO

ALTER TABLE Car
	ADD CONSTRAINT PK_Car PRIMARY KEY  CLUSTERED (id_car ASC)
GO

CREATE TABLE Client
( 
	id_client            integer  NOT NULL ,
	last_name            nvarchar(50)  NULL ,
	first_name           nvarchar(50)  NULL ,
	middle_name          nvarchar(50)  NULL ,
	passport_series      nchar(2)  NULL ,
	address              nvarchar(150)  NULL ,
	email                varchar(100)  NULL ,
	passport_number      varchar(9)  NULL ,
	phone                varchar(13)  NULL 
)
GO

ALTER TABLE Client
	ADD CONSTRAINT PK_Client PRIMARY KEY  CLUSTERED (id_client ASC)
GO

CREATE TABLE Color
( 
	id_color             integer  NOT NULL ,
	name_color           nvarchar(30)  NULL 
)
GO

ALTER TABLE Color
	ADD CONSTRAINT PK_Color PRIMARY KEY  CLUSTERED (id_color ASC)
GO

CREATE TABLE Country
( 
	id_country           integer  NOT NULL ,
	name_country         nvarchar(50)  NULL 
)
GO

ALTER TABLE Country
	ADD CONSTRAINT PK_Country PRIMARY KEY  CLUSTERED (id_country ASC)
GO

CREATE TABLE Model
( 
	id_model             integer  NOT NULL ,
	name_model           nvarchar(50)  NULL ,
	description          nvarchar(max)  NULL ,
	id_brand             integer  NOT NULL 
)
GO

ALTER TABLE Model
	ADD CONSTRAINT PK_Model PRIMARY KEY  CLUSTERED (id_model ASC)
GO

CREATE TABLE ModelColor
( 
	id_model             integer  NOT NULL ,
	id_color             integer  NOT NULL 
)
GO

ALTER TABLE ModelColor
	ADD CONSTRAINT PK_ModelColor PRIMARY KEY  CLUSTERED (id_model ASC,id_color ASC)
GO

CREATE TABLE ModelImage
( 
	id_image             integer  NOT NULL ,
	image_path           varchar(255)  NULL ,
	id_model             integer  NOT NULL 
)
GO

ALTER TABLE ModelImage
	ADD CONSTRAINT PK_ModelImage PRIMARY KEY  CLUSTERED (id_image ASC)
GO

CREATE TABLE Request
( 
	id_request           integer  NOT NULL ,
	request_type         varchar(15)  NULL ,
	status               varchar(15)  NULL ,
	comment              nvarchar(500)  NULL ,
	id_car               integer  NOT NULL ,
	id_user              integer  NOT NULL ,
	created_at           datetime  NULL ,
	preferred_date       datetime  NULL 
)
GO

ALTER TABLE Request
	ADD CONSTRAINT PK_Request PRIMARY KEY  CLUSTERED (id_request ASC)
GO

CREATE TABLE Sale
( 
	id_sale              integer  NOT NULL ,
	payment_method       varchar(10)  NULL ,
	payment_type         varchar(10)  NULL ,
	id_car               integer  NOT NULL ,
	id_client            integer  NOT NULL ,
	delivery             bit  NULL ,
	sale_price           numeric(12,2)  NULL ,
	id_manager           integer  NOT NULL ,
	sale_date            datetime  NULL 
)
GO

ALTER TABLE Sale
	ADD CONSTRAINT PK_Sale PRIMARY KEY  CLUSTERED (id_sale ASC)
GO

CREATE TABLE TechSpec
( 
	body_type            nvarchar(30)  NULL ,
	doors                tinyint  NULL ,
	seats                tinyint  NULL ,
	engine_type          nvarchar(20)  NULL ,
	engine_position      nvarchar(20)  NULL ,
	engine_volume        numeric(3,1)  NULL ,
	engine_power         int  NULL ,
	id_car               integer  NOT NULL 
)
GO

ALTER TABLE TechSpec
	ADD CONSTRAINT PK_TechSpec PRIMARY KEY  CLUSTERED (id_car ASC)
GO

ALTER TABLE AppUser
	ADD CONSTRAINT FK_AppUser_Client FOREIGN KEY (id_client) REFERENCES Client(id_client)
		ON DELETE NO ACTION
		ON UPDATE NO ACTION
GO

ALTER TABLE Car
	ADD CONSTRAINT FK_Car_Model FOREIGN KEY (id_model) REFERENCES Model(id_model)
		ON DELETE NO ACTION
		ON UPDATE NO ACTION
GO

ALTER TABLE Car
	ADD CONSTRAINT FK_Car_Color FOREIGN KEY (id_color) REFERENCES Color(id_color)
		ON DELETE NO ACTION
		ON UPDATE NO ACTION
GO

ALTER TABLE Car
	ADD CONSTRAINT FK_Car_Country FOREIGN KEY (id_country) REFERENCES Country(id_country)
		ON DELETE NO ACTION
		ON UPDATE NO ACTION
GO

ALTER TABLE Model
	ADD CONSTRAINT FK_Model_Brand FOREIGN KEY (id_brand) REFERENCES Brand(id_brand)
		ON DELETE NO ACTION
		ON UPDATE NO ACTION
GO

ALTER TABLE ModelColor
	ADD CONSTRAINT FK_ModelColor_Model FOREIGN KEY (id_model) REFERENCES Model(id_model)
		ON DELETE CASCADE
		ON UPDATE CASCADE
GO

ALTER TABLE ModelColor
	ADD CONSTRAINT FK_ModelColor_Color FOREIGN KEY (id_color) REFERENCES Color(id_color)
		ON DELETE NO ACTION
		ON UPDATE NO ACTION
GO

ALTER TABLE ModelImage
	ADD CONSTRAINT FK_ModelImage_Model FOREIGN KEY (id_model) REFERENCES Model(id_model)
		ON DELETE CASCADE
		ON UPDATE CASCADE
GO

ALTER TABLE Request
	ADD CONSTRAINT FK_Request_AppUser FOREIGN KEY (id_user) REFERENCES AppUser(id_user)
		ON DELETE NO ACTION
		ON UPDATE NO ACTION
GO

ALTER TABLE Request
	ADD CONSTRAINT FK_Request_Car FOREIGN KEY (id_car) REFERENCES Car(id_car)
		ON DELETE NO ACTION
		ON UPDATE NO ACTION
GO

ALTER TABLE Sale
	ADD CONSTRAINT FK_Sale_Car FOREIGN KEY (id_car) REFERENCES Car(id_car)
		ON DELETE NO ACTION
		ON UPDATE NO ACTION
GO

ALTER TABLE Sale
	ADD CONSTRAINT FK_Sale_Client FOREIGN KEY (id_client) REFERENCES Client(id_client)
		ON DELETE NO ACTION
		ON UPDATE NO ACTION
GO

ALTER TABLE Sale
	ADD CONSTRAINT FK_Sale_Manager FOREIGN KEY (id_manager) REFERENCES AppUser(id_user)
		ON DELETE NO ACTION
		ON UPDATE NO ACTION
GO

ALTER TABLE TechSpec
	ADD CONSTRAINT FK_TechSpec_Car FOREIGN KEY (id_car) REFERENCES Car(id_car)
		ON DELETE CASCADE
		ON UPDATE CASCADE
GO
