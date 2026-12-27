const { query } = require('./index');

async function findByLogin(login) {
  const rows = await query(
    `SELECT u.id_user, u.login, u.password_hash, u.role, u.is_active, u.id_client, c.first_name
     FROM AppUser u
     LEFT JOIN Client c ON c.id_client = u.id_client
     WHERE u.login = @login`,
    { login }
  );
  return rows[0] || null;
}

// клієнт міг купити авто в салоні й ще не мати входу на сайт
async function findClientByEmail(email) {
  const rows = await query('SELECT id_client, phone FROM Client WHERE email = @email', { email });
  return rows[0] || null;
}

async function getClient(idClient) {
  const rows = await query(
    `SELECT last_name, first_name, middle_name, phone, email
     FROM Client
     WHERE id_client = @idClient`,
    { idClient }
  );
  return rows[0];
}

async function createUserForClient(idClient, email, passwordHash) {
  await query(
    `INSERT INTO AppUser (login, password_hash, role, id_client)
     VALUES (@email, @passwordHash, 'client', @idClient)`,
    { idClient, email, passwordHash }
  );
}

// Client і AppUser в одній транзакції
async function createClientWithUser(client) {
  await query(
    `SET NOCOUNT ON;
     SET XACT_ABORT ON;
     BEGIN TRANSACTION;

     INSERT INTO Client (last_name, first_name, phone, email)
     VALUES (@last_name, @first_name, @phone, @email);

     INSERT INTO AppUser (login, password_hash, role, id_client)
     VALUES (@email, @passwordHash, 'client', CAST(SCOPE_IDENTITY() AS int));

     COMMIT TRANSACTION;`,
    client
  );
}

module.exports = {
  findByLogin,
  findClientByEmail,
  getClient,
  createUserForClient,
  createClientWithUser,
};
