const express = require('express');
const cars = require('../db/adminCars');
const validate = require('../middlewares/validate');
const { notFound } = require('../middlewares/errorHandler');
const { carSchema, BODY_TYPES, ENGINE_TYPES, ENGINE_POSITIONS } = require('../validators/car');

const router = express.Router();

const toOptions = (list) => list.map((text) => ({ value: text, text }));

const OPTIONS = {
  conditions: [{ value: 'new', text: 'Нове' }, { value: 'used', text: 'З пробігом' }],
  statuses: [{ value: 'in_stock', text: 'В наявності' }, { value: 'expected', text: 'Очікується' }],
  bodyTypes: toOptions(BODY_TYPES),
  engineTypes: toOptions(ENGINE_TYPES),
  enginePositions: toOptions(ENGINE_POSITIONS),
};

async function renderForm(res, idCar, values, errors) {
  const lists = await cars.getCarFormLists();

  res.render('admin/carForm', {
    title: idCar ? 'Редагування авто' : 'Нове авто',
    page: 'cars',
    action: idCar ? `/admin/cars/${idCar}` : '/admin/cars',
    models: lists.models.map((model) => ({ value: model.id_model, text: model.name })),
    colors: lists.colors.map((color) => ({ ...color, models: color.models.join(',') })),
    countries: lists.countries,
    options: OPTIONS,
    values,
    errors,
  });
}

// те саме перевіряє тригер TR_Car_ColorOfModel
async function checkColor(values, errors) {
  if (errors.id_model || errors.id_color) return;
  const { colors } = await cars.getCarFormLists();
  const color = colors.find((item) => item.id_color === Number(values.id_color));

  if (!color || !color.models.includes(Number(values.id_model))) {
    errors.id_color = 'Ця модель не випускається в такому кольорі';
  }
}

async function findCar(req, res, next) {
  const car = /^\d{1,9}$/.test(req.params.id) ? await cars.getCar(Number(req.params.id)) : null;

  if (!car) {
    notFound(req, res);
    return;
  }
  if (car.status === 'sold') {
    req.session.error = 'Продане авто змінювати не можна: воно входить до історії продажів';
    res.redirect('/admin/cars');
    return;
  }

  req.car = car;
  next();
}

router.get('/', async (req, res) => {
  res.render('admin/cars', { title: 'Авто на продаж', page: 'cars', cars: await cars.getAllCars() });
});

router.get('/new', async (req, res) => {
  const values = { condition: 'new', mileage: 0, status: 'in_stock', engine_position: 'спереду' };
  await renderForm(res, null, values, {});
});

router.post('/', validate(carSchema), async (req, res) => {
  await checkColor(req.values, req.errors);

  if (Object.keys(req.errors).length > 0) {
    res.status(400);
    await renderForm(res, null, req.values, req.errors);
    return;
  }

  await cars.createCar(req.values);
  req.session.message = 'Авто додано';
  res.redirect('/admin/cars');
});

router.get('/:id', findCar, async (req, res) => {
  await renderForm(res, req.car.id_car, req.car, {});
});

router.post('/:id', findCar, validate(carSchema), async (req, res) => {
  await checkColor(req.values, req.errors);

  if (Object.keys(req.errors).length > 0) {
    res.status(400);
    await renderForm(res, req.car.id_car, req.values, req.errors);
    return;
  }

  await cars.updateCar(req.car.id_car, req.values);
  req.session.message = 'Зміни збережено';
  res.redirect('/admin/cars');
});

router.post('/:id/delete', findCar, async (req, res) => {
  const isDeleted = await cars.deleteCar(req.car.id_car);

  if (isDeleted) {
    req.session.message = 'Авто видалено';
  } else {
    req.session.error = 'Авто не видалено: на нього є заявки клієнтів';
  }
  res.redirect('/admin/cars');
});

module.exports = router;
