const { query } = require('./index');

async function getBrands() {
  return query(
    `SELECT DISTINCT name_brand AS name
     FROM V_CarFull
     WHERE status <> 'sold'
     ORDER BY name_brand`
  );
}

async function getSearchLists() {
  const models = await query(
    `SELECT DISTINCT name_brand, name_model
     FROM V_CarFull
     WHERE status <> 'sold'
     ORDER BY name_brand, name_model`
  );
  const fuels = await query(
    `SELECT DISTINCT engine_type AS name
     FROM V_CarFull
     WHERE status <> 'sold'
     ORDER BY engine_type`
  );

  const brands = [];
  for (const row of models) {
    let brand = brands.find((item) => item.name === row.name_brand);
    if (!brand) {
      brand = { name: row.name_brand, models: [] };
      brands.push(brand);
    }
    brand.models.push(row.name_model);
  }

  return { brands, fuels };
}

module.exports = { getBrands, getSearchLists };
