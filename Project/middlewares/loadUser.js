// message і error показуємо один раз, потім видаляємо
function loadUser(req, res, next) {
  res.locals.user = req.session.user || null;
  res.locals.isAdmin = req.session.user?.role === 'admin';

  if (req.session.message) {
    res.locals.message = req.session.message;
    delete req.session.message;
  }
  if (req.session.error) {
    res.locals.error = req.session.error;
    delete req.session.error;
  }

  next();
}

module.exports = loadUser;
