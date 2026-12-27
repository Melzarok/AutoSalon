const { query } = require('./index');

const TYPES = { test_drive: 'Тест-драйв', purchase: 'Купівля' };
const STATUSES = {
  new: 'Нова',
  in_progress: 'В роботі',
  done: 'Виконана',
  rejected: 'Відхилена',
};

// 104 = дд.мм.рррр
const SELECT_REQUESTS = `
  SELECT r.id_request, r.id_car, r.request_type, r.status, r.comment,
         CONVERT(varchar(10), r.created_at, 104) AS created,
         CONVERT(varchar(10), r.preferred_date, 104) AS preferred,
         v.name_brand, v.name_model, v.year_made, v.status AS car_status
  FROM Request r
  JOIN V_CarFull v ON v.id_car = r.id_car`;

function toView(row) {
  return {
    ...row,
    car: `${row.name_brand} ${row.name_model} ${row.year_made}`,
    typeText: TYPES[row.request_type],
    statusText: STATUSES[row.status],
    carIsSold: row.car_status === 'sold',
  };
}

async function createRequest(idUser, values) {
  await query(
    `INSERT INTO Request (id_user, id_car, request_type, preferred_date, comment)
     VALUES (@idUser, @idCar, @type, NULLIF(@preferredDate, ''), NULLIF(@comment, ''))`,
    {
      idUser,
      idCar: values.id_car,
      type: values.request_type,
      preferredDate: values.preferred_date,
      comment: values.comment,
    }
  );
}

async function getUserRequests(idUser) {
  const rows = await query(
    `${SELECT_REQUESTS}
     WHERE r.id_user = @idUser
     ORDER BY r.created_at DESC`,
    { idUser }
  );
  return rows.map(toView);
}

async function getAllRequests() {
  const rows = await query(
    `SELECT req.*, c.last_name, c.first_name, c.phone, c.email
     FROM (${SELECT_REQUESTS}) req
     JOIN Request r ON r.id_request = req.id_request
     JOIN AppUser u ON u.id_user = r.id_user
     JOIN Client c ON c.id_client = u.id_client
     ORDER BY CASE req.status WHEN 'new' THEN 1 WHEN 'in_progress' THEN 2 ELSE 3 END,
              r.created_at DESC`
  );
  return rows.map(toView);
}

async function updateStatus(idRequest, status) {
  await query('UPDATE Request SET status = @status WHERE id_request = @idRequest', {
    idRequest,
    status,
  });
}

module.exports = { STATUSES, createRequest, getUserRequests, getAllRequests, updateStatus };
