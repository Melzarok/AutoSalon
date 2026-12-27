const express = require('express');
const { getLatestCars } = require('../db/cars');
const { getSearchLists } = require('../db/catalog');

const router = express.Router();

router.get('/', async (req, res) => {
  const cars = await getLatestCars(4);
  const search = await getSearchLists();
  res.render('home', { cars, search });
});

module.exports = router;
