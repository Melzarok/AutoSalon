function notFound(req, res) {
  res.status(404).render('error', {
    title: 'Сторінку не знайдено',
    code: 404,
    message: 'Такої сторінки немає. Перевірте адресу або поверніться на головну.',
  });
}

// next прибирати не можна: Express впізнає обробник помилок за 4 параметрами
function errorHandler(err, req, res, next) {
  console.error(err);

  if (res.headersSent) {
    next(err);
    return;
  }

  res.status(500).render('error', {
    title: 'Помилка сервера',
    code: 500,
    message: 'Щось пішло не так. Спробуйте оновити сторінку трохи пізніше.',
  });
}

module.exports = { notFound, errorHandler };
