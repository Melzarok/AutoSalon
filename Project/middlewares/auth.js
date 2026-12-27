function requireRole(role) {
  return (req, res, next) => {
    const user = req.session.user;

    if (!user) {
      // щоб повернутися сюди після входу
      if (req.method === 'GET') req.session.returnTo = req.originalUrl;
      res.redirect('/login');
      return;
    }

    if (user.role !== role) {
      res.status(403).render('error', {
        title: 'Немає доступу',
        code: 403,
        message: 'Ця сторінка недоступна для вашого облікового запису.',
      });
      return;
    }

    next();
  };
}

module.exports = { requireRole };
