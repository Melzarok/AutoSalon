const express = require('express');
const adminCarsRouter = require('./adminCars');
const adminModelsRouter = require('./adminModels');
const { STATUSES, getAllRequests, updateStatus } = require('../db/requests');

const router = express.Router();

router.get('/', async (req, res) => {
  const requests = await getAllRequests();
  const statuses = Object.keys(STATUSES).map((value) => ({ value, text: STATUSES[value] }));
  res.render('admin/requests', { title: 'Заявки клієнтів', page: 'requests', requests, statuses });
});

router.post('/requests/:id/status', async (req, res) => {
  const { status } = req.body ?? {};

  if (/^\d{1,9}$/.test(req.params.id) && Object.hasOwn(STATUSES, String(status))) {
    await updateStatus(Number(req.params.id), status);
    req.session.message = `Заявка №${req.params.id}: статус «${STATUSES[status]}»`;
  }
  res.redirect('/admin');
});

router.use('/cars', adminCarsRouter);
router.use('/models', adminModelsRouter);

module.exports = router;
