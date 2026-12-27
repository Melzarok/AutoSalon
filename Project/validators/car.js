const yup = require('yup');
const { getToday } = require('./request');

const BODY_TYPES = ['седан', 'ліфтбек', 'хетчбек', 'універсал', 'кросовер', 'купе', 'мінівен', 'пікап'];
const ENGINE_TYPES = ['бензин', 'дизель', 'гібрид', 'електро'];
const ENGINE_POSITIONS = ['спереду', 'ззаду', 'по центру'];

function wholeNumber(label, min, max) {
  const text = `${label}: ціле число від ${min} до ${max}`;
  return yup.number().typeError(text).required(text).integer(text).min(min, text).max(max, text);
}

const carSchema = yup.object({
  id_model: yup.number().typeError('Виберіть модель').required('Виберіть модель'),
  id_color: yup.number().typeError('Виберіть колір').required('Виберіть колір'),
  name_country: yup.string().trim().required('Введіть країну').max(50, 'Не більше 50 символів')
    .matches(/^[\p{L}'’ʼ -]+$/u, 'Тільки літери'),
  year_made: wholeNumber('Рік', 1990, new Date().getFullYear() + 1),
  price: wholeNumber('Ціна', 1, 1000000000),
  condition: yup.string().required('Виберіть стан').oneOf(['new', 'used'], 'Виберіть стан'),
  mileage: wholeNumber('Пробіг', 0, 2000000)
    .test('new-car', 'У нового авто пробіг має бути 0', (value, context) => context.parent.condition !== 'new' || value === 0),
  status: yup.string().required('Виберіть наявність').oneOf(['in_stock', 'expected'], 'Виберіть наявність'),
  arrival_date: yup.string().default('')
    .test('arrival', 'Вкажіть дату надходження', (value, context) =>
      context.parent.status !== 'expected' || /^\d{4}-\d{2}-\d{2}$/.test(value))
    .test('future', 'Дата вже минула', (value, context) =>
      context.parent.status !== 'expected' || value === '' || value >= getToday()),
  body_type: yup.string().required('Виберіть кузов').oneOf(BODY_TYPES, 'Виберіть кузов'),
  doors: wholeNumber('Двері', 2, 5),
  seats: wholeNumber('Місця', 1, 9),
  engine_type: yup.string().required('Виберіть двигун').oneOf(ENGINE_TYPES, 'Виберіть двигун'),
  engine_position: yup.string().required('Виберіть розташування').oneOf(ENGINE_POSITIONS, 'Виберіть розташування'),
  // в електро об'єму немає
  engine_volume: yup.number().transform((value, text) => (text === '' ? null : value)).nullable()
    .typeError("Об'єм: число від 0.6 до 9.9")
    .test('volume', "Об'єм: число від 0.6 до 9.9", (value, context) =>
      context.parent.engine_type === 'електро' || (value >= 0.6 && value <= 9.9)),
  engine_power: wholeNumber('Потужність', 1, 2500),
});

const modelSchema = yup.object({
  name_brand: yup.string().trim().required('Введіть марку').max(50, 'Не більше 50 символів'),
  name_model: yup.string().trim().required('Введіть назву моделі').max(50, 'Не більше 50 символів'),
  description: yup.string().trim().default('').max(500, 'Не більше 500 символів'),
  // один чекбокс приходить рядком, кілька - масивом
  colors: yup.array().transform((value, original) => [].concat(original ?? []))
    .of(yup.number().integer()).default([]),
  new_color: yup.string().trim().default('').max(30, 'Не більше 30 символів')
    .matches(/^[\p{L}'’ʼ -]*$/u, 'Тільки літери'),
});

module.exports = { carSchema, modelSchema, BODY_TYPES, ENGINE_TYPES, ENGINE_POSITIONS };
