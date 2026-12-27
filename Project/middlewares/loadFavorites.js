// cookie: favorites=1,5,10, записує js/favorites.js
function loadFavorites(req, res, next) {
  const text = typeof req.cookies.favorites === 'string' ? req.cookies.favorites : '';

  res.locals.favorites = text
    .split(',')
    .filter((id) => /^\d{1,9}$/.test(id))
    .map(Number)
    .slice(0, 50);

  next();
}

module.exports = loadFavorites;
