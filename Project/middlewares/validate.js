// req.values - очищені дані, req.errors - помилки по полях
function validate(schema) {
  return async (req, res, next) => {
    req.errors = {};

    try {
      req.values = await schema.validate(req.body ?? {}, { abortEarly: false, stripUnknown: true });
    } catch (err) {
      if (err.name !== 'ValidationError') throw err;

      req.values = req.body ?? {};
      for (const item of err.inner) {
        if (!req.errors[item.path]) req.errors[item.path] = item.message;
      }
    }

    req.isValid = Object.keys(req.errors).length === 0;
    next();
  };
}

module.exports = validate;
