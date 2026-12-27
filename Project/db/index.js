const sql = require('mssql/msnodesqlv8');

const { DB_SERVER, DB_NAME, DB_DRIVER } = process.env;

// вхід через Windows, тому логіна й пароля тут немає
const pool = new sql.ConnectionPool({
  connectionString:
    `Driver={${DB_DRIVER}};Server=${DB_SERVER};Database=${DB_NAME};` +
    'Trusted_Connection=yes;TrustServerCertificate=yes;',
});

// значення передавати тільки через params, не вставляти в текст запиту (SQL-ін'єкції)
async function query(text, params = {}) {
  await pool.connect();
  const request = pool.request();

  for (const name of Object.keys(params)) {
    request.input(name, params[name]);
  }

  const result = await request.query(text);
  return result.recordset;
}

module.exports = { query };
