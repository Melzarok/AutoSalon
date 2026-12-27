const express = require('express');
const models = require('../db/adminModels');
const validate = require('../middlewares/validate');
const { uploadPhoto, savePhoto } = require('../middlewares/uploadPhoto');
const { notFound } = require('../middlewares/errorHandler');
const { modelSchema } = require('../validators/car');

const router = express.Router();

// chosenColors: щоб після помилки у формі не злетіли позначені кольори
async function renderForm(res, model, values, errors, chosenColors) {
  const colors = await models.getColors(model ? model.id_model : 0);

  res.render('admin/modelForm', {
    title: model ? 'Редагування моделі' : 'Нова модель',
    page: 'models',
    action: model ? `/admin/models/${model.id_model}` : '/admin/models',
    photo: model ? model.photo : null,
    brands: await models.getBrandNames(),
    colors: colors.map((color) => ({
      ...color,
      isChosen: color.isUsed || (chosenColors ? chosenColors.includes(String(color.id_color)) : color.isChosen),
    })),
    values,
    errors,
  });
}

async function findModel(req, res, next) {
  const model = /^\d{1,9}$/.test(req.params.id) ? await models.getModel(Number(req.params.id)) : null;

  if (!model) {
    notFound(req, res);
    return;
  }
  req.model = model;
  next();
}

async function checkModel(req) {
  const { values, errors, model } = req;
  if (req.photoError) errors.photo = req.photoError;

  if (!errors.name_brand && !errors.name_model) {
    const sameModel = await models.findModel(values.name_brand, values.name_model);
    if (sameModel && sameModel.id_model !== model?.id_model) errors.name_model = 'Така модель уже є';
  }

  const usedColors = model ? (await models.getColors(model.id_model)).filter((color) => color.isUsed) : [];
  const hasColor = [].concat(values.colors ?? []).length > 0 || values.new_color || usedColors.length > 0;
  if (!hasColor && !errors.new_color) errors.new_color = 'Позначте або додайте хоча б один колір';
}

async function saveModel(req, res) {
  const { values, errors, model } = req;
  await checkModel(req);

  if (Object.keys(errors).length > 0) {
    res.status(400);
    await renderForm(res, model, values, errors, [].concat(values.colors ?? []).map(String));
    return;
  }

  const imagePath = req.file ? await savePhoto(req.file, `${values.name_brand} ${values.name_model}`) : null;

  if (model) {
    await models.updateModel(model.id_model, values, imagePath);
    req.session.message = 'Зміни збережено';
  } else {
    await models.createModel(values, imagePath);
    req.session.message = 'Модель додано. Тепер її можна вибрати для нового авто.';
  }
  res.redirect('/admin/models');
}

router.get('/', async (req, res) => {
  res.render('admin/models', { title: 'Марки й моделі', page: 'models', models: await models.getAllModels() });
});

router.get('/new', async (req, res) => {
  await renderForm(res, null, {}, {});
});

router.post('/', uploadPhoto, validate(modelSchema), saveModel);

router.get('/:id', findModel, async (req, res) => {
  await renderForm(res, req.model, req.model, {});
});

router.post('/:id', findModel, uploadPhoto, validate(modelSchema), saveModel);

module.exports = router;
