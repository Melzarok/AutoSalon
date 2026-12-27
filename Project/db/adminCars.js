const { query } = require('./index');

const STATUSES = { in_stock: 'В наявності', expected: 'Очікується', sold: 'Продано' };

async function getAllCars() {
  const rows = await query(
    `SELECT v.id_car, v.name_brand, v.name_model, v.name_color, v.year_made, v.price, v.mileage, v.status,
            (SELECT COUNT(*) FROM Request r WHERE r.id_car = v.id_car) AS requests
     FROM V_CarFull v
     ORDER BY v.id_car DESC`
  );

  return rows.map((row) => ({
    ...row,
    price: Number(row.price).toLocaleString('uk-UA'),
    mileage: Number(row.mileage).toLocaleString('uk-UA'),
    statusText: STATUSES[row.status],
    isSold: row.status === 'sold',
    canDelete: row.status !== 'sold' && row.requests === 0,
  }));
}

async function getCar(id) {
  const rows = await query(
    `SELECT c.id_car, c.id_model, c.id_color, co.name_country, c.year_made, c.price, c.condition,
            c.mileage, c.status, CONVERT(varchar(10), c.arrival_date, 23) AS arrival_date, -- 23: рррр-мм-дд
            t.body_type, t.doors, t.seats, t.engine_type, t.engine_position, t.engine_volume, t.engine_power
     FROM Car c
     JOIN Country co ON co.id_country = c.id_country
     JOIN TechSpec t ON t.id_car = c.id_car
     WHERE c.id_car = @id`,
    { id }
  );
  if (rows.length === 0) return null;

  const car = rows[0];
  return {
    ...car,
    price: Number(car.price),
    engine_volume: car.engine_volume === null ? '' : Number(car.engine_volume),
  };
}

async function getCarFormLists() {
  const models = await query(
    `SELECT m.id_model, b.name_brand + N' ' + m.name_model AS name
     FROM Model m
     JOIN Brand b ON b.id_brand = m.id_brand
     ORDER BY name`
  );
  const modelColors = await query(
    `SELECT c.id_color, c.name_color, mc.id_model
     FROM ModelColor mc
     JOIN Color c ON c.id_color = mc.id_color
     ORDER BY c.name_color`
  );
  const countries = await query('SELECT name_country AS name FROM Country ORDER BY name_country');

  const colors = [];
  for (const row of modelColors) {
    let color = colors.find((item) => item.id_color === row.id_color);
    if (!color) {
      color = { id_color: row.id_color, name: row.name_color, models: [] };
      colors.push(color);
    }
    color.models.push(row.id_model);
  }

  return { models, colors, countries };
}

function toParams(car) {
  return {
    idModel: car.id_model,
    idColor: car.id_color,
    country: car.name_country,
    year: car.year_made,
    price: car.price,
    condition: car.condition,
    mileage: car.mileage,
    status: car.status,
    arrivalDate: car.status === 'expected' ? car.arrival_date : '',
    bodyType: car.body_type,
    doors: car.doors,
    seats: car.seats,
    engineType: car.engine_type,
    enginePosition: car.engine_position,
    engineVolume: car.engine_type === 'електро' ? '' : String(car.engine_volume),
    enginePower: car.engine_power,
  };
}

const ADD_COUNTRY = `
  IF NOT EXISTS (SELECT 1 FROM Country WHERE name_country = @country)
    INSERT INTO Country (name_country) VALUES (@country);`;

// Car і TechSpec записуємо разом, в одній транзакції
async function createCar(car) {
  await query(
    `SET NOCOUNT ON;
     SET XACT_ABORT ON;
     BEGIN TRANSACTION;
     ${ADD_COUNTRY}

     INSERT INTO Car (id_model, id_color, id_country, year_made, price, condition, mileage, status, arrival_date)
     SELECT @idModel, @idColor, id_country, @year, @price, @condition, @mileage, @status, NULLIF(@arrivalDate, '')
     FROM Country
     WHERE name_country = @country;

     DECLARE @idCar int = SCOPE_IDENTITY();

     INSERT INTO TechSpec (id_car, body_type, doors, seats, engine_type, engine_position, engine_volume, engine_power)
     VALUES (@idCar, @bodyType, @doors, @seats, @engineType, @enginePosition,
             CAST(NULLIF(@engineVolume, '') AS numeric(3,1)), @enginePower);

     COMMIT TRANSACTION;`,
    toParams(car)
  );
}

async function updateCar(id, car) {
  await query(
    `SET NOCOUNT ON;
     SET XACT_ABORT ON;
     BEGIN TRANSACTION;
     ${ADD_COUNTRY}

     UPDATE Car
     SET id_model = @idModel, id_color = @idColor,
         id_country = (SELECT id_country FROM Country WHERE name_country = @country),
         year_made = @year, price = @price, condition = @condition, mileage = @mileage,
         status = @status, arrival_date = NULLIF(@arrivalDate, '')
     WHERE id_car = @id AND status <> 'sold';

     UPDATE TechSpec
     SET body_type = @bodyType, doors = @doors, seats = @seats, engine_type = @engineType,
         engine_position = @enginePosition,
         engine_volume = CAST(NULLIF(@engineVolume, '') AS numeric(3,1)), engine_power = @enginePower
     WHERE id_car IN (SELECT id_car FROM Car WHERE id_car = @id AND status <> 'sold');

     COMMIT TRANSACTION;`,
    { ...toParams(car), id }
  );
}

// продані та із заявками не видаляємо
async function deleteCar(id) {
  await query(
    `DELETE FROM Car
     WHERE id_car = @id AND status <> 'sold'
       AND NOT EXISTS (SELECT 1 FROM Request WHERE id_car = @id)`,
    { id }
  );
  const rows = await query('SELECT id_car FROM Car WHERE id_car = @id', { id });
  return rows.length === 0;
}

module.exports = { getAllCars, getCar, getCarFormLists, createCar, updateCar, deleteCar };
