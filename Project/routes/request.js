const express = require('express');
const { findCars } = require('../db/cars');
const { createRequest } = require('../db/requests');
const validate = require('../middlewares/validate');
const { requestSchema, getToday } = require('../validators/request');

const router = express.Router();

async function renderForm(res, cars, values, errors) {
  res.render('request', {
    title: 'Заявка',
    today: getToday(),
    cars: cars.map((car) => ({ ...car, selected: car.id === Number(values.id_car) })),
    values,
    errors,
  });
}

router.get('/', async (req, res) => {
  const cars = await findCars({});
  const type = req.query.type === 'purchase' ? 'purchase' : 'test_drive';
  await renderForm(res, cars, { request_type: type, id_car: req.query.car }, {});
});

router.post('/', validate(requestSchema), async (req, res) => {
  const { values, errors } = req;
  const cars = await findCars({});

  // авто могли продати, поки заповнювали форму
  if (!errors.id_car) {
    const car = cars.find((item) => item.id === Number(values.id_car));
    if (!car) {
      errors.id_car = 'Цього авто вже немає в наявності';
    } else if (car.isExpected && values.request_type === 'test_drive') {
      errors.id_car = 'Це авто ще не надійшло, на тест-драйв записатися не можна';
    }
  }

  if (Object.keys(errors).length > 0) {
    res.status(400);
    await renderForm(res, cars, values, errors);
    return;
  }

  await createRequest(req.session.user.id, values);
  req.session.message = 'Заявку надіслано. Менеджер зателефонує вам.';
  res.redirect('/cabinet');
});

module.exports = router;
