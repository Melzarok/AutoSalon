const fs = require('fs');
const path = require('path');
const { query } = require('./index');

const projectDir = path.join(__dirname, '..');

function photoOrNull(imagePath) {
  return imagePath && fs.existsSync(path.join(projectDir, imagePath)) ? `/${imagePath}` : null;
}

const SELECT_MODELS = `
  SELECT m.id_model, b.name_brand, m.name_model, m.description,
         (SELECT TOP 1 image_path FROM ModelImage mi WHERE mi.id_model = m.id_model ORDER BY mi.id_image) AS image_path,
         (SELECT COUNT(*) FROM Car c WHERE c.id_model = m.id_model) AS cars
  FROM Model m
  JOIN Brand b ON b.id_brand = m.id_brand`;

async function getAllModels() {
  const models = await query(`${SELECT_MODELS} ORDER BY b.name_brand, m.name_model`);
  const colors = await query(
    `SELECT mc.id_model, c.name_color
     FROM ModelColor mc
     JOIN Color c ON c.id_color = mc.id_color
     ORDER BY c.name_color`
  );

  return models.map((model) => ({
    ...model,
    photo: photoOrNull(model.image_path),
    colors: colors
      .filter((color) => color.id_model === model.id_model)
      .map((color) => color.name_color)
      .join(', '),
  }));
}

async function getModel(id) {
  const rows = await query(`${SELECT_MODELS} WHERE m.id_model = @id`, { id });
  if (rows.length === 0) return null;
  return { ...rows[0], photo: photoOrNull(rows[0].image_path) };
}

async function findModel(brand, name) {
  const rows = await query(
    `SELECT m.id_model
     FROM Model m
     JOIN Brand b ON b.id_brand = m.id_brand
     WHERE b.name_brand = @brand AND m.name_model = @name`,
    { brand, name }
  );
  return rows[0] || null;
}

// isUsed: у цьому кольорі вже є авто, прибирати не можна
async function getColors(idModel) {
  const rows = await query(
    `SELECT c.id_color, c.name_color,
            (SELECT COUNT(*) FROM ModelColor mc WHERE mc.id_color = c.id_color AND mc.id_model = @idModel) AS chosen,
            (SELECT COUNT(*) FROM Car WHERE Car.id_color = c.id_color AND Car.id_model = @idModel) AS cars
     FROM Color c
     ORDER BY c.name_color`,
    { idModel }
  );
  return rows.map((row) => ({
    id_color: row.id_color,
    name: row.name_color,
    isChosen: row.chosen > 0,
    isUsed: row.cars > 0,
  }));
}

async function getBrandNames() {
  return query('SELECT name_brand AS name FROM Brand ORDER BY name_brand');
}

const ADD_BRAND = `
  IF NOT EXISTS (SELECT 1 FROM Brand WHERE name_brand = @brand)
    INSERT INTO Brand (name_brand) VALUES (@brand);`;

// STRING_SPLIT: "1,3,5" -> окремі id
const SAVE_COLORS_AND_PHOTO = `
  IF @newColor <> '' AND NOT EXISTS (SELECT 1 FROM Color WHERE name_color = @newColor)
    INSERT INTO Color (name_color) VALUES (@newColor);

  INSERT INTO ModelColor (id_model, id_color)
  SELECT @idModel, c.id_color
  FROM Color c
  WHERE (c.name_color = @newColor
         OR c.id_color IN (SELECT CAST(value AS int) FROM STRING_SPLIT(@colorIds, ',')))
    AND NOT EXISTS (SELECT 1 FROM ModelColor mc WHERE mc.id_model = @idModel AND mc.id_color = c.id_color);

  IF @imagePath <> ''
  BEGIN
    DELETE FROM ModelImage WHERE id_model = @idModel;
    INSERT INTO ModelImage (id_model, image_path) VALUES (@idModel, @imagePath);
  END`;

function toParams(model, imagePath) {
  return {
    brand: model.name_brand,
    name: model.name_model,
    description: model.description,
    colorIds: model.colors.join(','),
    newColor: model.new_color,
    imagePath: imagePath || '',
  };
}

async function createModel(model, imagePath) {
  await query(
    `SET NOCOUNT ON;
     SET XACT_ABORT ON;
     BEGIN TRANSACTION;
     ${ADD_BRAND}

     INSERT INTO Model (id_brand, name_model, description)
     SELECT id_brand, @name, NULLIF(@description, '')
     FROM Brand
     WHERE name_brand = @brand;

     DECLARE @idModel int = SCOPE_IDENTITY();
     ${SAVE_COLORS_AND_PHOTO}

     COMMIT TRANSACTION;`,
    toParams(model, imagePath)
  );
}

async function updateModel(id, model, imagePath) {
  await query(
    `SET NOCOUNT ON;
     SET XACT_ABORT ON;
     BEGIN TRANSACTION;
     DECLARE @idModel int = @id;
     ${ADD_BRAND}

     UPDATE Model
     SET id_brand = (SELECT id_brand FROM Brand WHERE name_brand = @brand),
         name_model = @name, description = NULLIF(@description, '')
     WHERE id_model = @idModel;

     DELETE FROM ModelColor
     WHERE id_model = @idModel
       AND id_color NOT IN (SELECT CAST(value AS int) FROM STRING_SPLIT(@colorIds, ','))
       AND id_color NOT IN (SELECT id_color FROM Car WHERE id_model = @idModel);
     ${SAVE_COLORS_AND_PHOTO}

     COMMIT TRANSACTION;`,
    { ...toParams(model, imagePath), id }
  );
}

module.exports = {
  getAllModels,
  getModel,
  findModel,
  getColors,
  getBrandNames,
  createModel,
  updateModel,
};
