const yup = require('yup');

// рррр-мм-дд, як у input type="date"
function getToday() {
  return new Date().toLocaleDateString('sv-SE');
}

const requestSchema = yup.object({
  request_type: yup.string().required('Виберіть тип заявки')
    .oneOf(['test_drive', 'purchase'], 'Виберіть тип заявки'),
  id_car: yup.number().typeError('Виберіть авто').required('Виберіть авто').integer('Виберіть авто'),
  preferred_date: yup.string().default('')
    .test('format', 'Перевірте дату', (value) => value === '' || (/^\d{4}-\d{2}-\d{2}$/.test(value) && !Number.isNaN(Date.parse(value))))
    .test('future', 'Дата вже минула', (value) => value === '' || value >= getToday())
    .when('request_type', {
      is: 'test_drive',
      then: (schema) => schema.required('Виберіть дату тест-драйву'),
    }),
  comment: yup.string().trim().default('').max(500, 'Не більше 500 символів'),
});

module.exports = { requestSchema, getToday };
