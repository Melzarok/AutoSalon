const fs = require('fs');
const path = require('path');
const { query } = require('./index');

const projectDir = path.join(__dirname, '..');

// авто + перше фото його моделі
const SELECT_CARS = `
  SELECT v.*,
         -- дату, що минула, не показуємо
         CASE WHEN v.arrival_date >= CAST(GETDATE() AS date)
              THEN CONVERT(varchar(10), v.arrival_date, 104) END AS arrival_text,
         (SELECT TOP 1 mi.image_path
          FROM ModelImage mi
          JOIN Car c ON c.id_model = mi.id_model
          WHERE c.id_car = v.id_car
          ORDER BY mi.id_image) AS image_path
  FROM V_CarFull v`;

function formatNumber(value) {
  return Number(value).toLocaleString('uk-UA');
}

function toCard(row) {
  const isNew = row.condition === 'new';
  const isExpected = row.status === 'expected';
  const specs = [row.engine_type];

  if (row.engine_volume) specs.push(`${Number(row.engine_volume)} л`);
  specs.push(`${row.engine_power} к.с.`);
  specs.push(`${formatNumber(row.mileage)} км`);

  const hasPhoto = row.image_path && fs.existsSync(path.join(projectDir, row.image_path));

  return {
    id: row.id_car,
    title: `${row.name_brand} ${row.name_model} ${row.year_made}`,
    price: `${formatNumber(row.price)} ₴`,
    specs: specs.join(' · '),
    badge: isNew ? 'Нове' : 'З пробігом',
    badgeClass: isNew ? 'new' : 'used',
    photo: hasPhoto ? `/${row.image_path}` : null,
    isExpected,
    statusText: isExpected ? `Очікується ${row.arrival_text || ''}`.trim() : 'В наявності',
  };
}

async function getLatestCars(count) {
  const rows = await query(
    `SELECT TOP (@count) cars.*
     FROM (${SELECT_CARS}) cars
     WHERE cars.status = 'in_stock'
     ORDER BY cars.id_car DESC`,
    { count }
  );
  return rows.map(toCard);
}

// додаємо тільки вибрані фільтри
async function findCars(filters) {
  const conditions = ["v.status <> 'sold'"];
  const params = {};

  if (filters.condition) {
    conditions.push('v.condition = @condition');
    params.condition = filters.condition;
  }
  if (filters.brand) {
    conditions.push('v.name_brand = @brand');
    params.brand = filters.brand;
  }
  if (filters.model) {
    conditions.push('v.name_model = @model');
    params.model = filters.model;
  }
  if (filters.fuel) {
    conditions.push('v.engine_type = @fuel');
    params.fuel = filters.fuel;
  }
  if (filters.priceFrom) {
    conditions.push('v.price >= @priceFrom');
    params.priceFrom = filters.priceFrom;
  }
  if (filters.priceTo) {
    conditions.push('v.price <= @priceTo');
    params.priceTo = filters.priceTo;
  }

  const rows = await query(
    `${SELECT_CARS}
     WHERE ${conditions.join(' AND ')}
     ORDER BY v.name_brand, v.name_model, v.price`,
    params
  );
  return rows.map(toCard);
}

async function getCarsByIds(ids) {
  if (ids.length === 0) return [];

  const params = {};
  ids.forEach((id, index) => {
    params[`id${index}`] = id;
  });
  const names = Object.keys(params).map((name) => `@${name}`);

  const rows = await query(
    `${SELECT_CARS}
     WHERE v.status <> 'sold' AND v.id_car IN (${names.join(', ')})
     ORDER BY v.name_brand, v.name_model, v.price`,
    params
  );
  return rows.map(toCard);
}

async function getCarById(id) {
  const rows = await query(
    `SELECT cars.*, m.description, t.engine_position
     FROM (${SELECT_CARS}) cars
     JOIN Car c ON c.id_car = cars.id_car
     JOIN Model m ON m.id_model = c.id_model
     JOIN TechSpec t ON t.id_car = cars.id_car
     WHERE cars.id_car = @id AND cars.status <> 'sold'`,
    { id }
  );
  if (rows.length === 0) return null;

  const row = rows[0];
  const details = [
    { label: 'Рік випуску', value: row.year_made },
    { label: 'Пробіг', value: `${formatNumber(row.mileage)} км` },
    { label: 'Колір', value: row.name_color },
    { label: 'Країна', value: row.name_country },
    { label: 'Кузов', value: row.body_type },
    { label: 'Двері / місця', value: `${row.doors} / ${row.seats}` },
    { label: 'Двигун', value: row.engine_type },
    { label: 'Розташування двигуна', value: row.engine_position },
    { label: 'Потужність', value: `${row.engine_power} к.с.` },
  ];
  if (row.engine_volume) {
    details.push({ label: "Об'єм двигуна", value: `${Number(row.engine_volume)} л` });
  }

  return { ...toCard(row), description: row.description, details };
}

module.exports = { getLatestCars, findCars, getCarsByIds, getCarById };
