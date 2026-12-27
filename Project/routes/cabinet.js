const express = require('express');
const { getClient } = require('../db/users');
const { getUserRequests } = require('../db/requests');

const router = express.Router();

router.get('/', async (req, res) => {
  const { id, idClient } = req.session.user;
  const client = await getClient(idClient);
  const requests = await getUserRequests(id);
  res.render('cabinet', { title: 'Особистий кабінет', client, requests });
});

module.exports = router;
