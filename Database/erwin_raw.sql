
CREATE TABLE AppUser
( 
	id_user              integer  NOT NULL ,
	login                varchar(100)  NULL ,
	password_hash        varchar(60)  NULL ,
	role                 varchar(10)  NULL ,
	id_client            integer  NULL 
)
go



ALTER TABLE AppUser
	ADD CONSTRAINT XPK ÓËÒÚÛ‚‡˜ PRIMARY KEY  CLUSTERED (id_user ASC)
go



CREATE TABLE Brand
( 
	id_brand             integer  NOT NULL ,
	name_brand           nvarchar(50)  NULL 
)
go



ALTER TABLE Brand
	ADD CONSTRAINT XPKÃ‡Í‡ PRIMARY KEY  CLUSTERED (id_brand ASC)
go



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
go



ALTER TABLE Car
	ADD CONSTRAINT XPK¿‚ÚÓÏÓ·≥Î¸ PRIMARY KEY  CLUSTERED (id_car ASC)
go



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
go



ALTER TABLE Client
	ADD CONSTRAINT XPK Î≥∫ÌÚ PRIMARY KEY  CLUSTERED (id_client ASC)
go



CREATE TABLE Color
( 
	id_color             integer  NOT NULL ,
	name_color           nvarchar(30)  NULL 
)
go



ALTER TABLE Color
	ADD CONSTRAINT XPK ÓÎ≥ PRIMARY KEY  CLUSTERED (id_color ASC)
go



CREATE TABLE Country
( 
	id_country           integer  NOT NULL ,
	name_country         nvarchar(50)  NULL 
)
go



ALTER TABLE Country
	ADD CONSTRAINT XPK ‡øÌ‡ PRIMARY KEY  CLUSTERED (id_country ASC)
go



CREATE TABLE Model
( 
	id_model             integer  NOT NULL ,
	name_model           nvarchar(50)  NULL ,
	description          nvarchar(max)  NULL ,
	id_brand             integer  NOT NULL 
)
go



ALTER TABLE Model
	ADD CONSTRAINT XPKÃÓ‰ÂÎ¸ PRIMARY KEY  CLUSTERED (id_model ASC)
go



CREATE TABLE ModelColor
( 
	id_model             integer  NOT NULL ,
	id_color             integer  NOT NULL 
)
go



ALTER TABLE ModelColor
	ADD CONSTRAINT XPK ÓÎ≥_ÏÓ‰ÂÎ≥ PRIMARY KEY  CLUSTERED (id_model ASC,id_color ASC)
go



CREATE TABLE ModelImage
( 
	id_image             integer  NOT NULL ,
	image_path           varchar(255)  NULL ,
	id_model             integer  NOT NULL 
)
go



ALTER TABLE ModelImage
	ADD CONSTRAINT XPK‘ÓÚÓ_ÏÓ‰ÂÎ≥ PRIMARY KEY  CLUSTERED (id_image ASC)
go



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
go



ALTER TABLE Request
	ADD CONSTRAINT XPK«‡ˇ‚Í‡ PRIMARY KEY  CLUSTERED (id_request ASC)
go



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
go



ALTER TABLE Sale
	ADD CONSTRAINT XPKœÓ‰‡Ê PRIMARY KEY  CLUSTERED (id_sale ASC)
go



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
go



ALTER TABLE TechSpec
	ADD CONSTRAINT XPK“ÂıÌ≥˜Ì≥_‰‡Ì≥ PRIMARY KEY  CLUSTERED (id_car ASC)
go




ALTER TABLE AppUser
	ADD CONSTRAINT R_15 FOREIGN KEY (id_client) REFERENCES Client(id_client)
		ON DELETE NO ACTION
		ON UPDATE NO ACTION
go




ALTER TABLE Car
	ADD CONSTRAINT R_6 FOREIGN KEY (id_model) REFERENCES Model(id_model)
		ON DELETE NO ACTION
		ON UPDATE NO ACTION
go




ALTER TABLE Car
	ADD CONSTRAINT R_7 FOREIGN KEY (id_color) REFERENCES Color(id_color)
		ON DELETE NO ACTION
		ON UPDATE NO ACTION
go




ALTER TABLE Car
	ADD CONSTRAINT R_8 FOREIGN KEY (id_country) REFERENCES Country(id_country)
		ON DELETE NO ACTION
		ON UPDATE NO ACTION
go




ALTER TABLE Model
	ADD CONSTRAINT R_1 FOREIGN KEY (id_brand) REFERENCES Brand(id_brand)
		ON DELETE NO ACTION
		ON UPDATE NO ACTION
go




ALTER TABLE ModelColor
	ADD CONSTRAINT R_3 FOREIGN KEY (id_model) REFERENCES Model(id_model)
		ON DELETE CASCADE
		ON UPDATE CASCADE
go




ALTER TABLE ModelColor
	ADD CONSTRAINT R_4 FOREIGN KEY (id_color) REFERENCES Color(id_color)
		ON DELETE NO ACTION
		ON UPDATE NO ACTION
go




ALTER TABLE ModelImage
	ADD CONSTRAINT R_5 FOREIGN KEY (id_model) REFERENCES Model(id_model)
		ON DELETE CASCADE
		ON UPDATE CASCADE
go




ALTER TABLE Request
	ADD CONSTRAINT R_13 FOREIGN KEY (id_user) REFERENCES AppUser(id_user)
		ON DELETE NO ACTION
		ON UPDATE NO ACTION
go




ALTER TABLE Request
	ADD CONSTRAINT R_14 FOREIGN KEY (id_car) REFERENCES Car(id_car)
		ON DELETE NO ACTION
		ON UPDATE NO ACTION
go




ALTER TABLE Sale
	ADD CONSTRAINT R_10 FOREIGN KEY (id_car) REFERENCES Car(id_car)
		ON DELETE NO ACTION
		ON UPDATE NO ACTION
go




ALTER TABLE Sale
	ADD CONSTRAINT R_11 FOREIGN KEY (id_client) REFERENCES Client(id_client)
		ON DELETE NO ACTION
		ON UPDATE NO ACTION
go




ALTER TABLE Sale
	ADD CONSTRAINT R_12 FOREIGN KEY (id_manager) REFERENCES AppUser(id_user)
		ON DELETE NO ACTION
		ON UPDATE NO ACTION
go




ALTER TABLE TechSpec
	ADD CONSTRAINT R_9 FOREIGN KEY (id_car) REFERENCES Car(id_car)
		ON DELETE CASCADE
		ON UPDATE CASCADE
go




CREATE TRIGGER tD_AppUser ON AppUser FOR DELETE AS
/* ERwin Builtin Trigger */
/* DELETE trigger on AppUser */
BEGIN
  DECLARE  @errno   int,
           @errmsg  varchar(255)
    /* ERwin Builtin Trigger */
    /* AppUser  Sale on parent delete no action */
    /* ERWIN_RELATION:CHECKSUM="0002ecef", PARENT_OWNER="", PARENT_TABLE="AppUser"
    CHILD_OWNER="", CHILD_TABLE="Sale"
    P2C_VERB_PHRASE="", C2P_VERB_PHRASE="", 
    FK_CONSTRAINT="R_12", FK_COLUMNS="id_manager" */
    IF EXISTS (
      SELECT * FROM deleted,Sale
      WHERE
        /*  %JoinFKPK(Sale,deleted," = "," AND") */
        Sale.id_manager = deleted.id_user
    )
    BEGIN
      SELECT @errno  = 30001,
             @errmsg = 'Cannot delete AppUser because Sale exists.'
      GOTO ERROR
    END

    /* ERwin Builtin Trigger */
    /* AppUser  Request on parent delete no action */
    /* ERWIN_RELATION:CHECKSUM="00000000", PARENT_OWNER="", PARENT_TABLE="AppUser"
    CHILD_OWNER="", CHILD_TABLE="Request"
    P2C_VERB_PHRASE="", C2P_VERB_PHRASE="", 
    FK_CONSTRAINT="R_13", FK_COLUMNS="id_user" */
    IF EXISTS (
      SELECT * FROM deleted,Request
      WHERE
        /*  %JoinFKPK(Request,deleted," = "," AND") */
        Request.id_user = deleted.id_user
    )
    BEGIN
      SELECT @errno  = 30001,
             @errmsg = 'Cannot delete AppUser because Request exists.'
      GOTO ERROR
    END

    /* ERwin Builtin Trigger */
    /* Client  AppUser on child delete no action */
    /* ERWIN_RELATION:CHECKSUM="00000000", PARENT_OWNER="", PARENT_TABLE="Client"
    CHILD_OWNER="", CHILD_TABLE="AppUser"
    P2C_VERB_PHRASE="", C2P_VERB_PHRASE="", 
    FK_CONSTRAINT="R_15", FK_COLUMNS="id_client" */
    IF EXISTS (SELECT * FROM deleted,Client
      WHERE
        /* %JoinFKPK(deleted,Client," = "," AND") */
        deleted.id_client = Client.id_client AND
        NOT EXISTS (
          SELECT * FROM AppUser
          WHERE
            /* %JoinFKPK(AppUser,Client," = "," AND") */
            AppUser.id_client = Client.id_client
        )
    )
    BEGIN
      SELECT @errno  = 30010,
             @errmsg = 'Cannot delete last AppUser because Client exists.'
      GOTO ERROR
    END


    /* ERwin Builtin Trigger */
    RETURN
ERROR:
    raiserror @errno @errmsg
    rollback transaction
END

go


CREATE TRIGGER tU_AppUser ON AppUser FOR UPDATE AS
/* ERwin Builtin Trigger */
/* UPDATE trigger on AppUser */
BEGIN
  DECLARE  @NUMROWS int,
           @nullcnt int,
           @validcnt int,
           @insid_user integer,
           @errno   int,
           @errmsg  varchar(255)

  SELECT @NUMROWS = @@rowcount
  /* ERwin Builtin Trigger */
  /* AppUser  Sale on parent update no action */
  /* ERWIN_RELATION:CHECKSUM="00034d48", PARENT_OWNER="", PARENT_TABLE="AppUser"
    CHILD_OWNER="", CHILD_TABLE="Sale"
    P2C_VERB_PHRASE="", C2P_VERB_PHRASE="", 
    FK_CONSTRAINT="R_12", FK_COLUMNS="id_manager" */
  IF
    /* %ParentPK(" OR",UPDATE) */
    UPDATE(id_user)
  BEGIN
    IF EXISTS (
      SELECT * FROM deleted,Sale
      WHERE
        /*  %JoinFKPK(Sale,deleted," = "," AND") */
        Sale.id_manager = deleted.id_user
    )
    BEGIN
      SELECT @errno  = 30005,
             @errmsg = 'Cannot update AppUser because Sale exists.'
      GOTO ERROR
    END
  END

  /* ERwin Builtin Trigger */
  /* AppUser  Request on parent update no action */
  /* ERWIN_RELATION:CHECKSUM="00000000", PARENT_OWNER="", PARENT_TABLE="AppUser"
    CHILD_OWNER="", CHILD_TABLE="Request"
    P2C_VERB_PHRASE="", C2P_VERB_PHRASE="", 
    FK_CONSTRAINT="R_13", FK_COLUMNS="id_user" */
  IF
    /* %ParentPK(" OR",UPDATE) */
    UPDATE(id_user)
  BEGIN
    IF EXISTS (
      SELECT * FROM deleted,Request
      WHERE
        /*  %JoinFKPK(Request,deleted," = "," AND") */
        Request.id_user = deleted.id_user
    )
    BEGIN
      SELECT @errno  = 30005,
             @errmsg = 'Cannot update AppUser because Request exists.'
      GOTO ERROR
    END
  END

  /* ERwin Builtin Trigger */
  /* Client  AppUser on child update no action */
  /* ERWIN_RELATION:CHECKSUM="00000000", PARENT_OWNER="", PARENT_TABLE="Client"
    CHILD_OWNER="", CHILD_TABLE="AppUser"
    P2C_VERB_PHRASE="", C2P_VERB_PHRASE="", 
    FK_CONSTRAINT="R_15", FK_COLUMNS="id_client" */
  IF
    /* %ChildFK(" OR",UPDATE) */
    UPDATE(id_client)
  BEGIN
    SELECT @nullcnt = 0
    SELECT @validcnt = count(*)
      FROM inserted,Client
        WHERE
          /* %JoinFKPK(inserted,Client) */
          inserted.id_client = Client.id_client
    /* %NotnullFK(inserted," IS NULL","select @nullcnt = count(*) from inserted where"," AND") */
    select @nullcnt = count(*) from inserted where
      inserted.id_client IS NULL
    IF @validcnt + @nullcnt != @NUMROWS
    BEGIN
      SELECT @errno  = 30007,
             @errmsg = 'Cannot update AppUser because Client does not exist.'
      GOTO ERROR
    END
  END


  /* ERwin Builtin Trigger */
  RETURN
ERROR:
    raiserror @errno @errmsg
    rollback transaction
END

go




CREATE TRIGGER tD_Brand ON Brand FOR DELETE AS
/* ERwin Builtin Trigger */
/* DELETE trigger on Brand */
BEGIN
  DECLARE  @errno   int,
           @errmsg  varchar(255)
    /* ERwin Builtin Trigger */
    /* Brand  Model on parent delete no action */
    /* ERWIN_RELATION:CHECKSUM="0000e355", PARENT_OWNER="", PARENT_TABLE="Brand"
    CHILD_OWNER="", CHILD_TABLE="Model"
    P2C_VERB_PHRASE="", C2P_VERB_PHRASE="", 
    FK_CONSTRAINT="R_1", FK_COLUMNS="id_brand" */
    IF EXISTS (
      SELECT * FROM deleted,Model
      WHERE
        /*  %JoinFKPK(Model,deleted," = "," AND") */
        Model.id_brand = deleted.id_brand
    )
    BEGIN
      SELECT @errno  = 30001,
             @errmsg = 'Cannot delete Brand because Model exists.'
      GOTO ERROR
    END


    /* ERwin Builtin Trigger */
    RETURN
ERROR:
    raiserror @errno @errmsg
    rollback transaction
END

go


CREATE TRIGGER tU_Brand ON Brand FOR UPDATE AS
/* ERwin Builtin Trigger */
/* UPDATE trigger on Brand */
BEGIN
  DECLARE  @NUMROWS int,
           @nullcnt int,
           @validcnt int,
           @insid_brand integer,
           @errno   int,
           @errmsg  varchar(255)

  SELECT @NUMROWS = @@rowcount
  /* ERwin Builtin Trigger */
  /* Brand  Model on parent update no action */
  /* ERWIN_RELATION:CHECKSUM="0000fe34", PARENT_OWNER="", PARENT_TABLE="Brand"
    CHILD_OWNER="", CHILD_TABLE="Model"
    P2C_VERB_PHRASE="", C2P_VERB_PHRASE="", 
    FK_CONSTRAINT="R_1", FK_COLUMNS="id_brand" */
  IF
    /* %ParentPK(" OR",UPDATE) */
    UPDATE(id_brand)
  BEGIN
    IF EXISTS (
      SELECT * FROM deleted,Model
      WHERE
        /*  %JoinFKPK(Model,deleted," = "," AND") */
        Model.id_brand = deleted.id_brand
    )
    BEGIN
      SELECT @errno  = 30005,
             @errmsg = 'Cannot update Brand because Model exists.'
      GOTO ERROR
    END
  END


  /* ERwin Builtin Trigger */
  RETURN
ERROR:
    raiserror @errno @errmsg
    rollback transaction
END

go




CREATE TRIGGER tD_Car ON Car FOR DELETE AS
/* ERwin Builtin Trigger */
/* DELETE trigger on Car */
BEGIN
  DECLARE  @errno   int,
           @errmsg  varchar(255)
    /* ERwin Builtin Trigger */
    /* Car  TechSpec on parent delete cascade */
    /* ERWIN_RELATION:CHECKSUM="00058db7", PARENT_OWNER="", PARENT_TABLE="Car"
    CHILD_OWNER="", CHILD_TABLE="TechSpec"
    P2C_VERB_PHRASE="", C2P_VERB_PHRASE="", 
    FK_CONSTRAINT="R_9", FK_COLUMNS="id_car" */
    DELETE TechSpec
      FROM TechSpec,deleted
      WHERE
        /*  %JoinFKPK(TechSpec,deleted," = "," AND") */
        TechSpec.id_car = deleted.id_car

    /* ERwin Builtin Trigger */
    /* Car  Sale on parent delete no action */
    /* ERWIN_RELATION:CHECKSUM="00000000", PARENT_OWNER="", PARENT_TABLE="Car"
    CHILD_OWNER="", CHILD_TABLE="Sale"
    P2C_VERB_PHRASE="", C2P_VERB_PHRASE="", 
    FK_CONSTRAINT="R_10", FK_COLUMNS="id_car" */
    IF EXISTS (
      SELECT * FROM deleted,Sale
      WHERE
        /*  %JoinFKPK(Sale,deleted," = "," AND") */
        Sale.id_car = deleted.id_car
    )
    BEGIN
      SELECT @errno  = 30001,
             @errmsg = 'Cannot delete Car because Sale exists.'
      GOTO ERROR
    END

    /* ERwin Builtin Trigger */
    /* Car  Request on parent delete no action */
    /* ERWIN_RELATION:CHECKSUM="00000000", PARENT_OWNER="", PARENT_TABLE="Car"
    CHILD_OWNER="", CHILD_TABLE="Request"
    P2C_VERB_PHRASE="", C2P_VERB_PHRASE="", 
    FK_CONSTRAINT="R_14", FK_COLUMNS="id_car" */
    IF EXISTS (
      SELECT * FROM deleted,Request
      WHERE
        /*  %JoinFKPK(Request,deleted," = "," AND") */
        Request.id_car = deleted.id_car
    )
    BEGIN
      SELECT @errno  = 30001,
             @errmsg = 'Cannot delete Car because Request exists.'
      GOTO ERROR
    END

    /* ERwin Builtin Trigger */
    /* Model  Car on child delete no action */
    /* ERWIN_RELATION:CHECKSUM="00000000", PARENT_OWNER="", PARENT_TABLE="Model"
    CHILD_OWNER="", CHILD_TABLE="Car"
    P2C_VERB_PHRASE="", C2P_VERB_PHRASE="", 
    FK_CONSTRAINT="R_6", FK_COLUMNS="id_model" */
    IF EXISTS (SELECT * FROM deleted,Model
      WHERE
        /* %JoinFKPK(deleted,Model," = "," AND") */
        deleted.id_model = Model.id_model AND
        NOT EXISTS (
          SELECT * FROM Car
          WHERE
            /* %JoinFKPK(Car,Model," = "," AND") */
            Car.id_model = Model.id_model
        )
    )
    BEGIN
      SELECT @errno  = 30010,
             @errmsg = 'Cannot delete last Car because Model exists.'
      GOTO ERROR
    END

    /* ERwin Builtin Trigger */
    /* Color  Car on child delete no action */
    /* ERWIN_RELATION:CHECKSUM="00000000", PARENT_OWNER="", PARENT_TABLE="Color"
    CHILD_OWNER="", CHILD_TABLE="Car"
    P2C_VERB_PHRASE="", C2P_VERB_PHRASE="", 
    FK_CONSTRAINT="R_7", FK_COLUMNS="id_color" */
    IF EXISTS (SELECT * FROM deleted,Color
      WHERE
        /* %JoinFKPK(deleted,Color," = "," AND") */
        deleted.id_color = Color.id_color AND
        NOT EXISTS (
          SELECT * FROM Car
          WHERE
            /* %JoinFKPK(Car,Color," = "," AND") */
            Car.id_color = Color.id_color
        )
    )
    BEGIN
      SELECT @errno  = 30010,
             @errmsg = 'Cannot delete last Car because Color exists.'
      GOTO ERROR
    END

    /* ERwin Builtin Trigger */
    /* Country  Car on child delete no action */
    /* ERWIN_RELATION:CHECKSUM="00000000", PARENT_OWNER="", PARENT_TABLE="Country"
    CHILD_OWNER="", CHILD_TABLE="Car"
    P2C_VERB_PHRASE="", C2P_VERB_PHRASE="", 
    FK_CONSTRAINT="R_8", FK_COLUMNS="id_country" */
    IF EXISTS (SELECT * FROM deleted,Country
      WHERE
        /* %JoinFKPK(deleted,Country," = "," AND") */
        deleted.id_country = Country.id_country AND
        NOT EXISTS (
          SELECT * FROM Car
          WHERE
            /* %JoinFKPK(Car,Country," = "," AND") */
            Car.id_country = Country.id_country
        )
    )
    BEGIN
      SELECT @errno  = 30010,
             @errmsg = 'Cannot delete last Car because Country exists.'
      GOTO ERROR
    END


    /* ERwin Builtin Trigger */
    RETURN
ERROR:
    raiserror @errno @errmsg
    rollback transaction
END

go


CREATE TRIGGER tU_Car ON Car FOR UPDATE AS
/* ERwin Builtin Trigger */
/* UPDATE trigger on Car */
BEGIN
  DECLARE  @NUMROWS int,
           @nullcnt int,
           @validcnt int,
           @insid_car integer,
           @errno   int,
           @errmsg  varchar(255)

  SELECT @NUMROWS = @@rowcount
  /* ERwin Builtin Trigger */
  /* Car  TechSpec on parent update cascade */
  /* ERWIN_RELATION:CHECKSUM="0006b2f8", PARENT_OWNER="", PARENT_TABLE="Car"
    CHILD_OWNER="", CHILD_TABLE="TechSpec"
    P2C_VERB_PHRASE="", C2P_VERB_PHRASE="", 
    FK_CONSTRAINT="R_9", FK_COLUMNS="id_car" */
  IF
    /* %ParentPK(" OR",UPDATE) */
    UPDATE(id_car)
  BEGIN
    IF @NUMROWS = 1
    BEGIN
      SELECT @insid_car = inserted.id_car
        FROM inserted
      UPDATE TechSpec
      SET
        /*  %JoinFKPK(TechSpec,@ins," = ",",") */
        TechSpec.id_car = @insid_car
      FROM TechSpec,inserted,deleted
      WHERE
        /*  %JoinFKPK(TechSpec,deleted," = "," AND") */
        TechSpec.id_car = deleted.id_car
    END
    ELSE
    BEGIN
      SELECT @errno = 30006,
             @errmsg = 'Cannot cascade Car update because more than one row has been affected.'
      GOTO ERROR
    END
  END

  /* ERwin Builtin Trigger */
  /* Car  Sale on parent update no action */
  /* ERWIN_RELATION:CHECKSUM="00000000", PARENT_OWNER="", PARENT_TABLE="Car"
    CHILD_OWNER="", CHILD_TABLE="Sale"
    P2C_VERB_PHRASE="", C2P_VERB_PHRASE="", 
    FK_CONSTRAINT="R_10", FK_COLUMNS="id_car" */
  IF
    /* %ParentPK(" OR",UPDATE) */
    UPDATE(id_car)
  BEGIN
    IF EXISTS (
      SELECT * FROM deleted,Sale
      WHERE
        /*  %JoinFKPK(Sale,deleted," = "," AND") */
        Sale.id_car = deleted.id_car
    )
    BEGIN
      SELECT @errno  = 30005,
             @errmsg = 'Cannot update Car because Sale exists.'
      GOTO ERROR
    END
  END

  /* ERwin Builtin Trigger */
  /* Car  Request on parent update no action */
  /* ERWIN_RELATION:CHECKSUM="00000000", PARENT_OWNER="", PARENT_TABLE="Car"
    CHILD_OWNER="", CHILD_TABLE="Request"
    P2C_VERB_PHRASE="", C2P_VERB_PHRASE="", 
    FK_CONSTRAINT="R_14", FK_COLUMNS="id_car" */
  IF
    /* %ParentPK(" OR",UPDATE) */
    UPDATE(id_car)
  BEGIN
    IF EXISTS (
      SELECT * FROM deleted,Request
      WHERE
        /*  %JoinFKPK(Request,deleted," = "," AND") */
        Request.id_car = deleted.id_car
    )
    BEGIN
      SELECT @errno  = 30005,
             @errmsg = 'Cannot update Car because Request exists.'
      GOTO ERROR
    END
  END

  /* ERwin Builtin Trigger */
  /* Model  Car on child update no action */
  /* ERWIN_RELATION:CHECKSUM="00000000", PARENT_OWNER="", PARENT_TABLE="Model"
    CHILD_OWNER="", CHILD_TABLE="Car"
    P2C_VERB_PHRASE="", C2P_VERB_PHRASE="", 
    FK_CONSTRAINT="R_6", FK_COLUMNS="id_model" */
  IF
    /* %ChildFK(" OR",UPDATE) */
    UPDATE(id_model)
  BEGIN
    SELECT @nullcnt = 0
    SELECT @validcnt = count(*)
      FROM inserted,Model
        WHERE
          /* %JoinFKPK(inserted,Model) */
          inserted.id_model = Model.id_model
    /* %NotnullFK(inserted," IS NULL","select @nullcnt = count(*) from inserted where"," AND") */
    
    IF @validcnt + @nullcnt != @NUMROWS
    BEGIN
      SELECT @errno  = 30007,
             @errmsg = 'Cannot update Car because Model does not exist.'
      GOTO ERROR
    END
  END

  /* ERwin Builtin Trigger */
  /* Color  Car on child update no action */
  /* ERWIN_RELATION:CHECKSUM="00000000", PARENT_OWNER="", PARENT_TABLE="Color"
    CHILD_OWNER="", CHILD_TABLE="Car"
    P2C_VERB_PHRASE="", C2P_VERB_PHRASE="", 
    FK_CONSTRAINT="R_7", FK_COLUMNS="id_color" */
  IF
    /* %ChildFK(" OR",UPDATE) */
    UPDATE(id_color)
  BEGIN
    SELECT @nullcnt = 0
    SELECT @validcnt = count(*)
      FROM inserted,Color
        WHERE
          /* %JoinFKPK(inserted,Color) */
          inserted.id_color = Color.id_color
    /* %NotnullFK(inserted," IS NULL","select @nullcnt = count(*) from inserted where"," AND") */
    
    IF @validcnt + @nullcnt != @NUMROWS
    BEGIN
      SELECT @errno  = 30007,
             @errmsg = 'Cannot update Car because Color does not exist.'
      GOTO ERROR
    END
  END

  /* ERwin Builtin Trigger */
  /* Country  Car on child update no action */
  /* ERWIN_RELATION:CHECKSUM="00000000", PARENT_OWNER="", PARENT_TABLE="Country"
    CHILD_OWNER="", CHILD_TABLE="Car"
    P2C_VERB_PHRASE="", C2P_VERB_PHRASE="", 
    FK_CONSTRAINT="R_8", FK_COLUMNS="id_country" */
  IF
    /* %ChildFK(" OR",UPDATE) */
    UPDATE(id_country)
  BEGIN
    SELECT @nullcnt = 0
    SELECT @validcnt = count(*)
      FROM inserted,Country
        WHERE
          /* %JoinFKPK(inserted,Country) */
          inserted.id_country = Country.id_country
    /* %NotnullFK(inserted," IS NULL","select @nullcnt = count(*) from inserted where"," AND") */
    
    IF @validcnt + @nullcnt != @NUMROWS
    BEGIN
      SELECT @errno  = 30007,
             @errmsg = 'Cannot update Car because Country does not exist.'
      GOTO ERROR
    END
  END


  /* ERwin Builtin Trigger */
  RETURN
ERROR:
    raiserror @errno @errmsg
    rollback transaction
END

go




CREATE TRIGGER tD_Client ON Client FOR DELETE AS
/* ERwin Builtin Trigger */
/* DELETE trigger on Client */
BEGIN
  DECLARE  @errno   int,
           @errmsg  varchar(255)
    /* ERwin Builtin Trigger */
    /* Client  Sale on parent delete no action */
    /* ERWIN_RELATION:CHECKSUM="0001cc63", PARENT_OWNER="", PARENT_TABLE="Client"
    CHILD_OWNER="", CHILD_TABLE="Sale"
    P2C_VERB_PHRASE="", C2P_VERB_PHRASE="", 
    FK_CONSTRAINT="R_11", FK_COLUMNS="id_client" */
    IF EXISTS (
      SELECT * FROM deleted,Sale
      WHERE
        /*  %JoinFKPK(Sale,deleted," = "," AND") */
        Sale.id_client = deleted.id_client
    )
    BEGIN
      SELECT @errno  = 30001,
             @errmsg = 'Cannot delete Client because Sale exists.'
      GOTO ERROR
    END

    /* ERwin Builtin Trigger */
    /* Client  AppUser on parent delete no action */
    /* ERWIN_RELATION:CHECKSUM="00000000", PARENT_OWNER="", PARENT_TABLE="Client"
    CHILD_OWNER="", CHILD_TABLE="AppUser"
    P2C_VERB_PHRASE="", C2P_VERB_PHRASE="", 
    FK_CONSTRAINT="R_15", FK_COLUMNS="id_client" */
    IF EXISTS (
      SELECT * FROM deleted,AppUser
      WHERE
        /*  %JoinFKPK(AppUser,deleted," = "," AND") */
        AppUser.id_client = deleted.id_client
    )
    BEGIN
      SELECT @errno  = 30001,
             @errmsg = 'Cannot delete Client because AppUser exists.'
      GOTO ERROR
    END


    /* ERwin Builtin Trigger */
    RETURN
ERROR:
    raiserror @errno @errmsg
    rollback transaction
END

go


CREATE TRIGGER tU_Client ON Client FOR UPDATE AS
/* ERwin Builtin Trigger */
/* UPDATE trigger on Client */
BEGIN
  DECLARE  @NUMROWS int,
           @nullcnt int,
           @validcnt int,
           @insid_client integer,
           @errno   int,
           @errmsg  varchar(255)

  SELECT @NUMROWS = @@rowcount
  /* ERwin Builtin Trigger */
  /* Client  Sale on parent update no action */
  /* ERWIN_RELATION:CHECKSUM="0001f84c", PARENT_OWNER="", PARENT_TABLE="Client"
    CHILD_OWNER="", CHILD_TABLE="Sale"
    P2C_VERB_PHRASE="", C2P_VERB_PHRASE="", 
    FK_CONSTRAINT="R_11", FK_COLUMNS="id_client" */
  IF
    /* %ParentPK(" OR",UPDATE) */
    UPDATE(id_client)
  BEGIN
    IF EXISTS (
      SELECT * FROM deleted,Sale
      WHERE
        /*  %JoinFKPK(Sale,deleted," = "," AND") */
        Sale.id_client = deleted.id_client
    )
    BEGIN
      SELECT @errno  = 30005,
             @errmsg = 'Cannot update Client because Sale exists.'
      GOTO ERROR
    END
  END

  /* ERwin Builtin Trigger */
  /* Client  AppUser on parent update no action */
  /* ERWIN_RELATION:CHECKSUM="00000000", PARENT_OWNER="", PARENT_TABLE="Client"
    CHILD_OWNER="", CHILD_TABLE="AppUser"
    P2C_VERB_PHRASE="", C2P_VERB_PHRASE="", 
    FK_CONSTRAINT="R_15", FK_COLUMNS="id_client" */
  IF
    /* %ParentPK(" OR",UPDATE) */
    UPDATE(id_client)
  BEGIN
    IF EXISTS (
      SELECT * FROM deleted,AppUser
      WHERE
        /*  %JoinFKPK(AppUser,deleted," = "," AND") */
        AppUser.id_client = deleted.id_client
    )
    BEGIN
      SELECT @errno  = 30005,
             @errmsg = 'Cannot update Client because AppUser exists.'
      GOTO ERROR
    END
  END


  /* ERwin Builtin Trigger */
  RETURN
ERROR:
    raiserror @errno @errmsg
    rollback transaction
END

go




CREATE TRIGGER tD_Color ON Color FOR DELETE AS
/* ERwin Builtin Trigger */
/* DELETE trigger on Color */
BEGIN
  DECLARE  @errno   int,
           @errmsg  varchar(255)
    /* ERwin Builtin Trigger */
    /* Color  ModelColor on parent delete no action */
    /* ERWIN_RELATION:CHECKSUM="0001ae29", PARENT_OWNER="", PARENT_TABLE="Color"
    CHILD_OWNER="", CHILD_TABLE="ModelColor"
    P2C_VERB_PHRASE="", C2P_VERB_PHRASE="", 
    FK_CONSTRAINT="R_4", FK_COLUMNS="id_color" */
    IF EXISTS (
      SELECT * FROM deleted,ModelColor
      WHERE
        /*  %JoinFKPK(ModelColor,deleted," = "," AND") */
        ModelColor.id_color = deleted.id_color
    )
    BEGIN
      SELECT @errno  = 30001,
             @errmsg = 'Cannot delete Color because ModelColor exists.'
      GOTO ERROR
    END

    /* ERwin Builtin Trigger */
    /* Color  Car on parent delete no action */
    /* ERWIN_RELATION:CHECKSUM="00000000", PARENT_OWNER="", PARENT_TABLE="Color"
    CHILD_OWNER="", CHILD_TABLE="Car"
    P2C_VERB_PHRASE="", C2P_VERB_PHRASE="", 
    FK_CONSTRAINT="R_7", FK_COLUMNS="id_color" */
    IF EXISTS (
      SELECT * FROM deleted,Car
      WHERE
        /*  %JoinFKPK(Car,deleted," = "," AND") */
        Car.id_color = deleted.id_color
    )
    BEGIN
      SELECT @errno  = 30001,
             @errmsg = 'Cannot delete Color because Car exists.'
      GOTO ERROR
    END


    /* ERwin Builtin Trigger */
    RETURN
ERROR:
    raiserror @errno @errmsg
    rollback transaction
END

go


CREATE TRIGGER tU_Color ON Color FOR UPDATE AS
/* ERwin Builtin Trigger */
/* UPDATE trigger on Color */
BEGIN
  DECLARE  @NUMROWS int,
           @nullcnt int,
           @validcnt int,
           @insid_color integer,
           @errno   int,
           @errmsg  varchar(255)

  SELECT @NUMROWS = @@rowcount
  /* ERwin Builtin Trigger */
  /* Color  ModelColor on parent update no action */
  /* ERWIN_RELATION:CHECKSUM="0001f886", PARENT_OWNER="", PARENT_TABLE="Color"
    CHILD_OWNER="", CHILD_TABLE="ModelColor"
    P2C_VERB_PHRASE="", C2P_VERB_PHRASE="", 
    FK_CONSTRAINT="R_4", FK_COLUMNS="id_color" */
  IF
    /* %ParentPK(" OR",UPDATE) */
    UPDATE(id_color)
  BEGIN
    IF EXISTS (
      SELECT * FROM deleted,ModelColor
      WHERE
        /*  %JoinFKPK(ModelColor,deleted," = "," AND") */
        ModelColor.id_color = deleted.id_color
    )
    BEGIN
      SELECT @errno  = 30005,
             @errmsg = 'Cannot update Color because ModelColor exists.'
      GOTO ERROR
    END
  END

  /* ERwin Builtin Trigger */
  /* Color  Car on parent update no action */
  /* ERWIN_RELATION:CHECKSUM="00000000", PARENT_OWNER="", PARENT_TABLE="Color"
    CHILD_OWNER="", CHILD_TABLE="Car"
    P2C_VERB_PHRASE="", C2P_VERB_PHRASE="", 
    FK_CONSTRAINT="R_7", FK_COLUMNS="id_color" */
  IF
    /* %ParentPK(" OR",UPDATE) */
    UPDATE(id_color)
  BEGIN
    IF EXISTS (
      SELECT * FROM deleted,Car
      WHERE
        /*  %JoinFKPK(Car,deleted," = "," AND") */
        Car.id_color = deleted.id_color
    )
    BEGIN
      SELECT @errno  = 30005,
             @errmsg = 'Cannot update Color because Car exists.'
      GOTO ERROR
    END
  END


  /* ERwin Builtin Trigger */
  RETURN
ERROR:
    raiserror @errno @errmsg
    rollback transaction
END

go




CREATE TRIGGER tD_Country ON Country FOR DELETE AS
/* ERwin Builtin Trigger */
/* DELETE trigger on Country */
BEGIN
  DECLARE  @errno   int,
           @errmsg  varchar(255)
    /* ERwin Builtin Trigger */
    /* Country  Car on parent delete no action */
    /* ERWIN_RELATION:CHECKSUM="0000d176", PARENT_OWNER="", PARENT_TABLE="Country"
    CHILD_OWNER="", CHILD_TABLE="Car"
    P2C_VERB_PHRASE="", C2P_VERB_PHRASE="", 
    FK_CONSTRAINT="R_8", FK_COLUMNS="id_country" */
    IF EXISTS (
      SELECT * FROM deleted,Car
      WHERE
        /*  %JoinFKPK(Car,deleted," = "," AND") */
        Car.id_country = deleted.id_country
    )
    BEGIN
      SELECT @errno  = 30001,
             @errmsg = 'Cannot delete Country because Car exists.'
      GOTO ERROR
    END


    /* ERwin Builtin Trigger */
    RETURN
ERROR:
    raiserror @errno @errmsg
    rollback transaction
END

go


CREATE TRIGGER tU_Country ON Country FOR UPDATE AS
/* ERwin Builtin Trigger */
/* UPDATE trigger on Country */
BEGIN
  DECLARE  @NUMROWS int,
           @nullcnt int,
           @validcnt int,
           @insid_country integer,
           @errno   int,
           @errmsg  varchar(255)

  SELECT @NUMROWS = @@rowcount
  /* ERwin Builtin Trigger */
  /* Country  Car on parent update no action */
  /* ERWIN_RELATION:CHECKSUM="0000fc15", PARENT_OWNER="", PARENT_TABLE="Country"
    CHILD_OWNER="", CHILD_TABLE="Car"
    P2C_VERB_PHRASE="", C2P_VERB_PHRASE="", 
    FK_CONSTRAINT="R_8", FK_COLUMNS="id_country" */
  IF
    /* %ParentPK(" OR",UPDATE) */
    UPDATE(id_country)
  BEGIN
    IF EXISTS (
      SELECT * FROM deleted,Car
      WHERE
        /*  %JoinFKPK(Car,deleted," = "," AND") */
        Car.id_country = deleted.id_country
    )
    BEGIN
      SELECT @errno  = 30005,
             @errmsg = 'Cannot update Country because Car exists.'
      GOTO ERROR
    END
  END


  /* ERwin Builtin Trigger */
  RETURN
ERROR:
    raiserror @errno @errmsg
    rollback transaction
END

go




CREATE TRIGGER tD_Model ON Model FOR DELETE AS
/* ERwin Builtin Trigger */
/* DELETE trigger on Model */
BEGIN
  DECLARE  @errno   int,
           @errmsg  varchar(255)
    /* ERwin Builtin Trigger */
    /* Model  ModelColor on parent delete cascade */
    /* ERWIN_RELATION:CHECKSUM="00036836", PARENT_OWNER="", PARENT_TABLE="Model"
    CHILD_OWNER="", CHILD_TABLE="ModelColor"
    P2C_VERB_PHRASE="", C2P_VERB_PHRASE="", 
    FK_CONSTRAINT="R_3", FK_COLUMNS="id_model" */
    DELETE ModelColor
      FROM ModelColor,deleted
      WHERE
        /*  %JoinFKPK(ModelColor,deleted," = "," AND") */
        ModelColor.id_model = deleted.id_model

    /* ERwin Builtin Trigger */
    /* Model  ModelImage on parent delete cascade */
    /* ERWIN_RELATION:CHECKSUM="00000000", PARENT_OWNER="", PARENT_TABLE="Model"
    CHILD_OWNER="", CHILD_TABLE="ModelImage"
    P2C_VERB_PHRASE="", C2P_VERB_PHRASE="", 
    FK_CONSTRAINT="R_5", FK_COLUMNS="id_model" */
    DELETE ModelImage
      FROM ModelImage,deleted
      WHERE
        /*  %JoinFKPK(ModelImage,deleted," = "," AND") */
        ModelImage.id_model = deleted.id_model

    /* ERwin Builtin Trigger */
    /* Model  Car on parent delete no action */
    /* ERWIN_RELATION:CHECKSUM="00000000", PARENT_OWNER="", PARENT_TABLE="Model"
    CHILD_OWNER="", CHILD_TABLE="Car"
    P2C_VERB_PHRASE="", C2P_VERB_PHRASE="", 
    FK_CONSTRAINT="R_6", FK_COLUMNS="id_model" */
    IF EXISTS (
      SELECT * FROM deleted,Car
      WHERE
        /*  %JoinFKPK(Car,deleted," = "," AND") */
        Car.id_model = deleted.id_model
    )
    BEGIN
      SELECT @errno  = 30001,
             @errmsg = 'Cannot delete Model because Car exists.'
      GOTO ERROR
    END

    /* ERwin Builtin Trigger */
    /* Brand  Model on child delete no action */
    /* ERWIN_RELATION:CHECKSUM="00000000", PARENT_OWNER="", PARENT_TABLE="Brand"
    CHILD_OWNER="", CHILD_TABLE="Model"
    P2C_VERB_PHRASE="", C2P_VERB_PHRASE="", 
    FK_CONSTRAINT="R_1", FK_COLUMNS="id_brand" */
    IF EXISTS (SELECT * FROM deleted,Brand
      WHERE
        /* %JoinFKPK(deleted,Brand," = "," AND") */
        deleted.id_brand = Brand.id_brand AND
        NOT EXISTS (
          SELECT * FROM Model
          WHERE
            /* %JoinFKPK(Model,Brand," = "," AND") */
            Model.id_brand = Brand.id_brand
        )
    )
    BEGIN
      SELECT @errno  = 30010,
             @errmsg = 'Cannot delete last Model because Brand exists.'
      GOTO ERROR
    END


    /* ERwin Builtin Trigger */
    RETURN
ERROR:
    raiserror @errno @errmsg
    rollback transaction
END

go


CREATE TRIGGER tU_Model ON Model FOR UPDATE AS
/* ERwin Builtin Trigger */
/* UPDATE trigger on Model */
BEGIN
  DECLARE  @NUMROWS int,
           @nullcnt int,
           @validcnt int,
           @insid_model integer,
           @errno   int,
           @errmsg  varchar(255)

  SELECT @NUMROWS = @@rowcount
  /* ERwin Builtin Trigger */
  /* Model  ModelColor on parent update cascade */
  /* ERWIN_RELATION:CHECKSUM="0004eee7", PARENT_OWNER="", PARENT_TABLE="Model"
    CHILD_OWNER="", CHILD_TABLE="ModelColor"
    P2C_VERB_PHRASE="", C2P_VERB_PHRASE="", 
    FK_CONSTRAINT="R_3", FK_COLUMNS="id_model" */
  IF
    /* %ParentPK(" OR",UPDATE) */
    UPDATE(id_model)
  BEGIN
    IF @NUMROWS = 1
    BEGIN
      SELECT @insid_model = inserted.id_model
        FROM inserted
      UPDATE ModelColor
      SET
        /*  %JoinFKPK(ModelColor,@ins," = ",",") */
        ModelColor.id_model = @insid_model
      FROM ModelColor,inserted,deleted
      WHERE
        /*  %JoinFKPK(ModelColor,deleted," = "," AND") */
        ModelColor.id_model = deleted.id_model
    END
    ELSE
    BEGIN
      SELECT @errno = 30006,
             @errmsg = 'Cannot cascade Model update because more than one row has been affected.'
      GOTO ERROR
    END
  END

  /* ERwin Builtin Trigger */
  /* Model  ModelImage on parent update cascade */
  /* ERWIN_RELATION:CHECKSUM="00000000", PARENT_OWNER="", PARENT_TABLE="Model"
    CHILD_OWNER="", CHILD_TABLE="ModelImage"
    P2C_VERB_PHRASE="", C2P_VERB_PHRASE="", 
    FK_CONSTRAINT="R_5", FK_COLUMNS="id_model" */
  IF
    /* %ParentPK(" OR",UPDATE) */
    UPDATE(id_model)
  BEGIN
    IF @NUMROWS = 1
    BEGIN
      SELECT @insid_model = inserted.id_model
        FROM inserted
      UPDATE ModelImage
      SET
        /*  %JoinFKPK(ModelImage,@ins," = ",",") */
        ModelImage.id_model = @insid_model
      FROM ModelImage,inserted,deleted
      WHERE
        /*  %JoinFKPK(ModelImage,deleted," = "," AND") */
        ModelImage.id_model = deleted.id_model
    END
    ELSE
    BEGIN
      SELECT @errno = 30006,
             @errmsg = 'Cannot cascade Model update because more than one row has been affected.'
      GOTO ERROR
    END
  END

  /* ERwin Builtin Trigger */
  /* Model  Car on parent update no action */
  /* ERWIN_RELATION:CHECKSUM="00000000", PARENT_OWNER="", PARENT_TABLE="Model"
    CHILD_OWNER="", CHILD_TABLE="Car"
    P2C_VERB_PHRASE="", C2P_VERB_PHRASE="", 
    FK_CONSTRAINT="R_6", FK_COLUMNS="id_model" */
  IF
    /* %ParentPK(" OR",UPDATE) */
    UPDATE(id_model)
  BEGIN
    IF EXISTS (
      SELECT * FROM deleted,Car
      WHERE
        /*  %JoinFKPK(Car,deleted," = "," AND") */
        Car.id_model = deleted.id_model
    )
    BEGIN
      SELECT @errno  = 30005,
             @errmsg = 'Cannot update Model because Car exists.'
      GOTO ERROR
    END
  END

  /* ERwin Builtin Trigger */
  /* Brand  Model on child update no action */
  /* ERWIN_RELATION:CHECKSUM="00000000", PARENT_OWNER="", PARENT_TABLE="Brand"
    CHILD_OWNER="", CHILD_TABLE="Model"
    P2C_VERB_PHRASE="", C2P_VERB_PHRASE="", 
    FK_CONSTRAINT="R_1", FK_COLUMNS="id_brand" */
  IF
    /* %ChildFK(" OR",UPDATE) */
    UPDATE(id_brand)
  BEGIN
    SELECT @nullcnt = 0
    SELECT @validcnt = count(*)
      FROM inserted,Brand
        WHERE
          /* %JoinFKPK(inserted,Brand) */
          inserted.id_brand = Brand.id_brand
    /* %NotnullFK(inserted," IS NULL","select @nullcnt = count(*) from inserted where"," AND") */
    
    IF @validcnt + @nullcnt != @NUMROWS
    BEGIN
      SELECT @errno  = 30007,
             @errmsg = 'Cannot update Model because Brand does not exist.'
      GOTO ERROR
    END
  END


  /* ERwin Builtin Trigger */
  RETURN
ERROR:
    raiserror @errno @errmsg
    rollback transaction
END

go




CREATE TRIGGER tD_ModelColor ON ModelColor FOR DELETE AS
/* ERwin Builtin Trigger */
/* DELETE trigger on ModelColor */
BEGIN
  DECLARE  @errno   int,
           @errmsg  varchar(255)
    /* ERwin Builtin Trigger */
    /* Model  ModelColor on child delete no action */
    /* ERWIN_RELATION:CHECKSUM="0002394f", PARENT_OWNER="", PARENT_TABLE="Model"
    CHILD_OWNER="", CHILD_TABLE="ModelColor"
    P2C_VERB_PHRASE="", C2P_VERB_PHRASE="", 
    FK_CONSTRAINT="R_3", FK_COLUMNS="id_model" */
    IF EXISTS (SELECT * FROM deleted,Model
      WHERE
        /* %JoinFKPK(deleted,Model," = "," AND") */
        deleted.id_model = Model.id_model AND
        NOT EXISTS (
          SELECT * FROM ModelColor
          WHERE
            /* %JoinFKPK(ModelColor,Model," = "," AND") */
            ModelColor.id_model = Model.id_model
        )
    )
    BEGIN
      SELECT @errno  = 30010,
             @errmsg = 'Cannot delete last ModelColor because Model exists.'
      GOTO ERROR
    END

    /* ERwin Builtin Trigger */
    /* Color  ModelColor on child delete no action */
    /* ERWIN_RELATION:CHECKSUM="00000000", PARENT_OWNER="", PARENT_TABLE="Color"
    CHILD_OWNER="", CHILD_TABLE="ModelColor"
    P2C_VERB_PHRASE="", C2P_VERB_PHRASE="", 
    FK_CONSTRAINT="R_4", FK_COLUMNS="id_color" */
    IF EXISTS (SELECT * FROM deleted,Color
      WHERE
        /* %JoinFKPK(deleted,Color," = "," AND") */
        deleted.id_color = Color.id_color AND
        NOT EXISTS (
          SELECT * FROM ModelColor
          WHERE
            /* %JoinFKPK(ModelColor,Color," = "," AND") */
            ModelColor.id_color = Color.id_color
        )
    )
    BEGIN
      SELECT @errno  = 30010,
             @errmsg = 'Cannot delete last ModelColor because Color exists.'
      GOTO ERROR
    END


    /* ERwin Builtin Trigger */
    RETURN
ERROR:
    raiserror @errno @errmsg
    rollback transaction
END

go


CREATE TRIGGER tU_ModelColor ON ModelColor FOR UPDATE AS
/* ERwin Builtin Trigger */
/* UPDATE trigger on ModelColor */
BEGIN
  DECLARE  @NUMROWS int,
           @nullcnt int,
           @validcnt int,
           @insid_model integer, 
           @insid_color integer,
           @errno   int,
           @errmsg  varchar(255)

  SELECT @NUMROWS = @@rowcount
  /* ERwin Builtin Trigger */
  /* Model  ModelColor on child update no action */
  /* ERWIN_RELATION:CHECKSUM="00028375", PARENT_OWNER="", PARENT_TABLE="Model"
    CHILD_OWNER="", CHILD_TABLE="ModelColor"
    P2C_VERB_PHRASE="", C2P_VERB_PHRASE="", 
    FK_CONSTRAINT="R_3", FK_COLUMNS="id_model" */
  IF
    /* %ChildFK(" OR",UPDATE) */
    UPDATE(id_model)
  BEGIN
    SELECT @nullcnt = 0
    SELECT @validcnt = count(*)
      FROM inserted,Model
        WHERE
          /* %JoinFKPK(inserted,Model) */
          inserted.id_model = Model.id_model
    /* %NotnullFK(inserted," IS NULL","select @nullcnt = count(*) from inserted where"," AND") */
    
    IF @validcnt + @nullcnt != @NUMROWS
    BEGIN
      SELECT @errno  = 30007,
             @errmsg = 'Cannot update ModelColor because Model does not exist.'
      GOTO ERROR
    END
  END

  /* ERwin Builtin Trigger */
  /* Color  ModelColor on child update no action */
  /* ERWIN_RELATION:CHECKSUM="00000000", PARENT_OWNER="", PARENT_TABLE="Color"
    CHILD_OWNER="", CHILD_TABLE="ModelColor"
    P2C_VERB_PHRASE="", C2P_VERB_PHRASE="", 
    FK_CONSTRAINT="R_4", FK_COLUMNS="id_color" */
  IF
    /* %ChildFK(" OR",UPDATE) */
    UPDATE(id_color)
  BEGIN
    SELECT @nullcnt = 0
    SELECT @validcnt = count(*)
      FROM inserted,Color
        WHERE
          /* %JoinFKPK(inserted,Color) */
          inserted.id_color = Color.id_color
    /* %NotnullFK(inserted," IS NULL","select @nullcnt = count(*) from inserted where"," AND") */
    
    IF @validcnt + @nullcnt != @NUMROWS
    BEGIN
      SELECT @errno  = 30007,
             @errmsg = 'Cannot update ModelColor because Color does not exist.'
      GOTO ERROR
    END
  END


  /* ERwin Builtin Trigger */
  RETURN
ERROR:
    raiserror @errno @errmsg
    rollback transaction
END

go




CREATE TRIGGER tD_ModelImage ON ModelImage FOR DELETE AS
/* ERwin Builtin Trigger */
/* DELETE trigger on ModelImage */
BEGIN
  DECLARE  @errno   int,
           @errmsg  varchar(255)
    /* ERwin Builtin Trigger */
    /* Model  ModelImage on child delete no action */
    /* ERWIN_RELATION:CHECKSUM="00011b01", PARENT_OWNER="", PARENT_TABLE="Model"
    CHILD_OWNER="", CHILD_TABLE="ModelImage"
    P2C_VERB_PHRASE="", C2P_VERB_PHRASE="", 
    FK_CONSTRAINT="R_5", FK_COLUMNS="id_model" */
    IF EXISTS (SELECT * FROM deleted,Model
      WHERE
        /* %JoinFKPK(deleted,Model," = "," AND") */
        deleted.id_model = Model.id_model AND
        NOT EXISTS (
          SELECT * FROM ModelImage
          WHERE
            /* %JoinFKPK(ModelImage,Model," = "," AND") */
            ModelImage.id_model = Model.id_model
        )
    )
    BEGIN
      SELECT @errno  = 30010,
             @errmsg = 'Cannot delete last ModelImage because Model exists.'
      GOTO ERROR
    END


    /* ERwin Builtin Trigger */
    RETURN
ERROR:
    raiserror @errno @errmsg
    rollback transaction
END

go


CREATE TRIGGER tU_ModelImage ON ModelImage FOR UPDATE AS
/* ERwin Builtin Trigger */
/* UPDATE trigger on ModelImage */
BEGIN
  DECLARE  @NUMROWS int,
           @nullcnt int,
           @validcnt int,
           @insid_image integer,
           @errno   int,
           @errmsg  varchar(255)

  SELECT @NUMROWS = @@rowcount
  /* ERwin Builtin Trigger */
  /* Model  ModelImage on child update no action */
  /* ERWIN_RELATION:CHECKSUM="000136d6", PARENT_OWNER="", PARENT_TABLE="Model"
    CHILD_OWNER="", CHILD_TABLE="ModelImage"
    P2C_VERB_PHRASE="", C2P_VERB_PHRASE="", 
    FK_CONSTRAINT="R_5", FK_COLUMNS="id_model" */
  IF
    /* %ChildFK(" OR",UPDATE) */
    UPDATE(id_model)
  BEGIN
    SELECT @nullcnt = 0
    SELECT @validcnt = count(*)
      FROM inserted,Model
        WHERE
          /* %JoinFKPK(inserted,Model) */
          inserted.id_model = Model.id_model
    /* %NotnullFK(inserted," IS NULL","select @nullcnt = count(*) from inserted where"," AND") */
    
    IF @validcnt + @nullcnt != @NUMROWS
    BEGIN
      SELECT @errno  = 30007,
             @errmsg = 'Cannot update ModelImage because Model does not exist.'
      GOTO ERROR
    END
  END


  /* ERwin Builtin Trigger */
  RETURN
ERROR:
    raiserror @errno @errmsg
    rollback transaction
END

go




CREATE TRIGGER tD_Request ON Request FOR DELETE AS
/* ERwin Builtin Trigger */
/* DELETE trigger on Request */
BEGIN
  DECLARE  @errno   int,
           @errmsg  varchar(255)
    /* ERwin Builtin Trigger */
    /* AppUser  Request on child delete no action */
    /* ERWIN_RELATION:CHECKSUM="000215d7", PARENT_OWNER="", PARENT_TABLE="AppUser"
    CHILD_OWNER="", CHILD_TABLE="Request"
    P2C_VERB_PHRASE="", C2P_VERB_PHRASE="", 
    FK_CONSTRAINT="R_13", FK_COLUMNS="id_user" */
    IF EXISTS (SELECT * FROM deleted,AppUser
      WHERE
        /* %JoinFKPK(deleted,AppUser," = "," AND") */
        deleted.id_user = AppUser.id_user AND
        NOT EXISTS (
          SELECT * FROM Request
          WHERE
            /* %JoinFKPK(Request,AppUser," = "," AND") */
            Request.id_user = AppUser.id_user
        )
    )
    BEGIN
      SELECT @errno  = 30010,
             @errmsg = 'Cannot delete last Request because AppUser exists.'
      GOTO ERROR
    END

    /* ERwin Builtin Trigger */
    /* Car  Request on child delete no action */
    /* ERWIN_RELATION:CHECKSUM="00000000", PARENT_OWNER="", PARENT_TABLE="Car"
    CHILD_OWNER="", CHILD_TABLE="Request"
    P2C_VERB_PHRASE="", C2P_VERB_PHRASE="", 
    FK_CONSTRAINT="R_14", FK_COLUMNS="id_car" */
    IF EXISTS (SELECT * FROM deleted,Car
      WHERE
        /* %JoinFKPK(deleted,Car," = "," AND") */
        deleted.id_car = Car.id_car AND
        NOT EXISTS (
          SELECT * FROM Request
          WHERE
            /* %JoinFKPK(Request,Car," = "," AND") */
            Request.id_car = Car.id_car
        )
    )
    BEGIN
      SELECT @errno  = 30010,
             @errmsg = 'Cannot delete last Request because Car exists.'
      GOTO ERROR
    END


    /* ERwin Builtin Trigger */
    RETURN
ERROR:
    raiserror @errno @errmsg
    rollback transaction
END

go


CREATE TRIGGER tU_Request ON Request FOR UPDATE AS
/* ERwin Builtin Trigger */
/* UPDATE trigger on Request */
BEGIN
  DECLARE  @NUMROWS int,
           @nullcnt int,
           @validcnt int,
           @insid_request integer,
           @errno   int,
           @errmsg  varchar(255)

  SELECT @NUMROWS = @@rowcount
  /* ERwin Builtin Trigger */
  /* AppUser  Request on child update no action */
  /* ERWIN_RELATION:CHECKSUM="000265ce", PARENT_OWNER="", PARENT_TABLE="AppUser"
    CHILD_OWNER="", CHILD_TABLE="Request"
    P2C_VERB_PHRASE="", C2P_VERB_PHRASE="", 
    FK_CONSTRAINT="R_13", FK_COLUMNS="id_user" */
  IF
    /* %ChildFK(" OR",UPDATE) */
    UPDATE(id_user)
  BEGIN
    SELECT @nullcnt = 0
    SELECT @validcnt = count(*)
      FROM inserted,AppUser
        WHERE
          /* %JoinFKPK(inserted,AppUser) */
          inserted.id_user = AppUser.id_user
    /* %NotnullFK(inserted," IS NULL","select @nullcnt = count(*) from inserted where"," AND") */
    
    IF @validcnt + @nullcnt != @NUMROWS
    BEGIN
      SELECT @errno  = 30007,
             @errmsg = 'Cannot update Request because AppUser does not exist.'
      GOTO ERROR
    END
  END

  /* ERwin Builtin Trigger */
  /* Car  Request on child update no action */
  /* ERWIN_RELATION:CHECKSUM="00000000", PARENT_OWNER="", PARENT_TABLE="Car"
    CHILD_OWNER="", CHILD_TABLE="Request"
    P2C_VERB_PHRASE="", C2P_VERB_PHRASE="", 
    FK_CONSTRAINT="R_14", FK_COLUMNS="id_car" */
  IF
    /* %ChildFK(" OR",UPDATE) */
    UPDATE(id_car)
  BEGIN
    SELECT @nullcnt = 0
    SELECT @validcnt = count(*)
      FROM inserted,Car
        WHERE
          /* %JoinFKPK(inserted,Car) */
          inserted.id_car = Car.id_car
    /* %NotnullFK(inserted," IS NULL","select @nullcnt = count(*) from inserted where"," AND") */
    
    IF @validcnt + @nullcnt != @NUMROWS
    BEGIN
      SELECT @errno  = 30007,
             @errmsg = 'Cannot update Request because Car does not exist.'
      GOTO ERROR
    END
  END


  /* ERwin Builtin Trigger */
  RETURN
ERROR:
    raiserror @errno @errmsg
    rollback transaction
END

go




CREATE TRIGGER tD_Sale ON Sale FOR DELETE AS
/* ERwin Builtin Trigger */
/* DELETE trigger on Sale */
BEGIN
  DECLARE  @errno   int,
           @errmsg  varchar(255)
    /* ERwin Builtin Trigger */
    /* Car  Sale on child delete no action */
    /* ERWIN_RELATION:CHECKSUM="00032eb5", PARENT_OWNER="", PARENT_TABLE="Car"
    CHILD_OWNER="", CHILD_TABLE="Sale"
    P2C_VERB_PHRASE="", C2P_VERB_PHRASE="", 
    FK_CONSTRAINT="R_10", FK_COLUMNS="id_car" */
    IF EXISTS (SELECT * FROM deleted,Car
      WHERE
        /* %JoinFKPK(deleted,Car," = "," AND") */
        deleted.id_car = Car.id_car AND
        NOT EXISTS (
          SELECT * FROM Sale
          WHERE
            /* %JoinFKPK(Sale,Car," = "," AND") */
            Sale.id_car = Car.id_car
        )
    )
    BEGIN
      SELECT @errno  = 30010,
             @errmsg = 'Cannot delete last Sale because Car exists.'
      GOTO ERROR
    END

    /* ERwin Builtin Trigger */
    /* Client  Sale on child delete no action */
    /* ERWIN_RELATION:CHECKSUM="00000000", PARENT_OWNER="", PARENT_TABLE="Client"
    CHILD_OWNER="", CHILD_TABLE="Sale"
    P2C_VERB_PHRASE="", C2P_VERB_PHRASE="", 
    FK_CONSTRAINT="R_11", FK_COLUMNS="id_client" */
    IF EXISTS (SELECT * FROM deleted,Client
      WHERE
        /* %JoinFKPK(deleted,Client," = "," AND") */
        deleted.id_client = Client.id_client AND
        NOT EXISTS (
          SELECT * FROM Sale
          WHERE
            /* %JoinFKPK(Sale,Client," = "," AND") */
            Sale.id_client = Client.id_client
        )
    )
    BEGIN
      SELECT @errno  = 30010,
             @errmsg = 'Cannot delete last Sale because Client exists.'
      GOTO ERROR
    END

    /* ERwin Builtin Trigger */
    /* AppUser  Sale on child delete no action */
    /* ERWIN_RELATION:CHECKSUM="00000000", PARENT_OWNER="", PARENT_TABLE="AppUser"
    CHILD_OWNER="", CHILD_TABLE="Sale"
    P2C_VERB_PHRASE="", C2P_VERB_PHRASE="", 
    FK_CONSTRAINT="R_12", FK_COLUMNS="id_manager" */
    IF EXISTS (SELECT * FROM deleted,AppUser
      WHERE
        /* %JoinFKPK(deleted,AppUser," = "," AND") */
        deleted.id_manager = AppUser.id_user AND
        NOT EXISTS (
          SELECT * FROM Sale
          WHERE
            /* %JoinFKPK(Sale,AppUser," = "," AND") */
            Sale.id_manager = AppUser.id_user
        )
    )
    BEGIN
      SELECT @errno  = 30010,
             @errmsg = 'Cannot delete last Sale because AppUser exists.'
      GOTO ERROR
    END


    /* ERwin Builtin Trigger */
    RETURN
ERROR:
    raiserror @errno @errmsg
    rollback transaction
END

go


CREATE TRIGGER tU_Sale ON Sale FOR UPDATE AS
/* ERwin Builtin Trigger */
/* UPDATE trigger on Sale */
BEGIN
  DECLARE  @NUMROWS int,
           @nullcnt int,
           @validcnt int,
           @insid_sale integer,
           @errno   int,
           @errmsg  varchar(255)

  SELECT @NUMROWS = @@rowcount
  /* ERwin Builtin Trigger */
  /* Car  Sale on child update no action */
  /* ERWIN_RELATION:CHECKSUM="00039a78", PARENT_OWNER="", PARENT_TABLE="Car"
    CHILD_OWNER="", CHILD_TABLE="Sale"
    P2C_VERB_PHRASE="", C2P_VERB_PHRASE="", 
    FK_CONSTRAINT="R_10", FK_COLUMNS="id_car" */
  IF
    /* %ChildFK(" OR",UPDATE) */
    UPDATE(id_car)
  BEGIN
    SELECT @nullcnt = 0
    SELECT @validcnt = count(*)
      FROM inserted,Car
        WHERE
          /* %JoinFKPK(inserted,Car) */
          inserted.id_car = Car.id_car
    /* %NotnullFK(inserted," IS NULL","select @nullcnt = count(*) from inserted where"," AND") */
    
    IF @validcnt + @nullcnt != @NUMROWS
    BEGIN
      SELECT @errno  = 30007,
             @errmsg = 'Cannot update Sale because Car does not exist.'
      GOTO ERROR
    END
  END

  /* ERwin Builtin Trigger */
  /* Client  Sale on child update no action */
  /* ERWIN_RELATION:CHECKSUM="00000000", PARENT_OWNER="", PARENT_TABLE="Client"
    CHILD_OWNER="", CHILD_TABLE="Sale"
    P2C_VERB_PHRASE="", C2P_VERB_PHRASE="", 
    FK_CONSTRAINT="R_11", FK_COLUMNS="id_client" */
  IF
    /* %ChildFK(" OR",UPDATE) */
    UPDATE(id_client)
  BEGIN
    SELECT @nullcnt = 0
    SELECT @validcnt = count(*)
      FROM inserted,Client
        WHERE
          /* %JoinFKPK(inserted,Client) */
          inserted.id_client = Client.id_client
    /* %NotnullFK(inserted," IS NULL","select @nullcnt = count(*) from inserted where"," AND") */
    
    IF @validcnt + @nullcnt != @NUMROWS
    BEGIN
      SELECT @errno  = 30007,
             @errmsg = 'Cannot update Sale because Client does not exist.'
      GOTO ERROR
    END
  END

  /* ERwin Builtin Trigger */
  /* AppUser  Sale on child update no action */
  /* ERWIN_RELATION:CHECKSUM="00000000", PARENT_OWNER="", PARENT_TABLE="AppUser"
    CHILD_OWNER="", CHILD_TABLE="Sale"
    P2C_VERB_PHRASE="", C2P_VERB_PHRASE="", 
    FK_CONSTRAINT="R_12", FK_COLUMNS="id_manager" */
  IF
    /* %ChildFK(" OR",UPDATE) */
    UPDATE(id_manager)
  BEGIN
    SELECT @nullcnt = 0
    SELECT @validcnt = count(*)
      FROM inserted,AppUser
        WHERE
          /* %JoinFKPK(inserted,AppUser) */
          inserted.id_manager = AppUser.id_user
    /* %NotnullFK(inserted," IS NULL","select @nullcnt = count(*) from inserted where"," AND") */
    
    IF @validcnt + @nullcnt != @NUMROWS
    BEGIN
      SELECT @errno  = 30007,
             @errmsg = 'Cannot update Sale because AppUser does not exist.'
      GOTO ERROR
    END
  END


  /* ERwin Builtin Trigger */
  RETURN
ERROR:
    raiserror @errno @errmsg
    rollback transaction
END

go




CREATE TRIGGER tD_TechSpec ON TechSpec FOR DELETE AS
/* ERwin Builtin Trigger */
/* DELETE trigger on TechSpec */
BEGIN
  DECLARE  @errno   int,
           @errmsg  varchar(255)
    /* ERwin Builtin Trigger */
    /* Car  TechSpec on child delete no action */
    /* ERWIN_RELATION:CHECKSUM="00010f6b", PARENT_OWNER="", PARENT_TABLE="Car"
    CHILD_OWNER="", CHILD_TABLE="TechSpec"
    P2C_VERB_PHRASE="", C2P_VERB_PHRASE="", 
    FK_CONSTRAINT="R_9", FK_COLUMNS="id_car" */
    IF EXISTS (SELECT * FROM deleted,Car
      WHERE
        /* %JoinFKPK(deleted,Car," = "," AND") */
        deleted.id_car = Car.id_car AND
        NOT EXISTS (
          SELECT * FROM TechSpec
          WHERE
            /* %JoinFKPK(TechSpec,Car," = "," AND") */
            TechSpec.id_car = Car.id_car
        )
    )
    BEGIN
      SELECT @errno  = 30010,
             @errmsg = 'Cannot delete last TechSpec because Car exists.'
      GOTO ERROR
    END


    /* ERwin Builtin Trigger */
    RETURN
ERROR:
    raiserror @errno @errmsg
    rollback transaction
END

go


CREATE TRIGGER tU_TechSpec ON TechSpec FOR UPDATE AS
/* ERwin Builtin Trigger */
/* UPDATE trigger on TechSpec */
BEGIN
  DECLARE  @NUMROWS int,
           @nullcnt int,
           @validcnt int,
           @insid_car integer,
           @errno   int,
           @errmsg  varchar(255)

  SELECT @NUMROWS = @@rowcount
  /* ERwin Builtin Trigger */
  /* Car  TechSpec on child update no action */
  /* ERWIN_RELATION:CHECKSUM="00012dff", PARENT_OWNER="", PARENT_TABLE="Car"
    CHILD_OWNER="", CHILD_TABLE="TechSpec"
    P2C_VERB_PHRASE="", C2P_VERB_PHRASE="", 
    FK_CONSTRAINT="R_9", FK_COLUMNS="id_car" */
  IF
    /* %ChildFK(" OR",UPDATE) */
    UPDATE(id_car)
  BEGIN
    SELECT @nullcnt = 0
    SELECT @validcnt = count(*)
      FROM inserted,Car
        WHERE
          /* %JoinFKPK(inserted,Car) */
          inserted.id_car = Car.id_car
    /* %NotnullFK(inserted," IS NULL","select @nullcnt = count(*) from inserted where"," AND") */
    
    IF @validcnt + @nullcnt != @NUMROWS
    BEGIN
      SELECT @errno  = 30007,
             @errmsg = 'Cannot update TechSpec because Car does not exist.'
      GOTO ERROR
    END
  END


  /* ERwin Builtin Trigger */
  RETURN
ERROR:
    raiserror @errno @errmsg
    rollback transaction
END

go


