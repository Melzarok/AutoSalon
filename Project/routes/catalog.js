const express = require('express');
const { findCars, getCarById } = require('../db/cars');
const { getSearchLists } = require('../db/catalog');
const { notFound } = require('../middlewares/errorHandler');

const router = express.Router();

// в адресі може бути що завгодно, тому перевіряємо
function readText(value) {
  return typeof value === 'string' ? value.trim() : '';
}

function readPrice(value) {
  const price = Number(value);
  return Number.isInteger(price) && price > 0 ? price : null;
}

function readFilters(queryParams) {
  const condition = readText(queryParams.condition);

  return {
    condition: ['new', 'used'].includes(condition) ? condition : '',
    brand: readText(queryParams.brand),
    model: readText(queryParams.model),
    fuel: readText(queryParams.fuel),
    priceFrom: readPrice(queryParams.price_from),
    priceTo: readPrice(queryParams.price_to),
  };
}

function getTitle(filters) {
  if (filters.condition === 'new') return 'Нові авто';
  if (filters.condition === 'used') return 'Авто з пробігом';
  return 'Каталог авто';
}

router.get('/', async (req, res) => {
  const filters = readFilters(req.query);
  const cars = await findCars(filters);
  const search = await getSearchLists();

  res.render('catalog', { title: getTitle(filters), filters, cars, search, count: cars.length });
});

router.get('/:id', async (req, res) => {
  const isNumber = /^\d{1,9}$/.test(req.params.id);
  const car = isNumber ? await getCarById(Number(req.params.id)) : null;

  if (!car) {
    notFound(req, res);
    return;
  }

  res.render('car', { title: car.title, car });
});

module.exports = router;
