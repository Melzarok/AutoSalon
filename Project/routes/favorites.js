const express = require('express');
const { getCarsByIds } = require('../db/cars');

const router = express.Router();

router.get('/', async (req, res) => {
  const cars = await getCarsByIds(res.locals.favorites);

  // прибираємо з cookie продані авто
  res.locals.favorites = cars.map((car) => car.id);
  res.cookie('favorites', res.locals.favorites.join(','), {
    maxAge: 1000 * 60 * 60 * 24 * 365,
    sameSite: 'lax',
  });

  res.render('favorites', { title: 'Обране', cars });
});

module.exports = router;
