const { getBrands } = require('../db/catalog');

async function loadMenu(req, res, next) {
  res.locals.menuBrands = await getBrands();
  next();
}

module.exports = loadMenu;
