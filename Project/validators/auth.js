const yup = require('yup');

const NAME = /^[\p{L}'’ʼ -]+$/u;
const PHONE = /^\+380\d{9}$/;
const EMAIL = /^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/;

// 050 111-22-33 -> +380501112233
function cleanPhone(value) {
  const digits = (value || '').replace(/[\s()-]/g, '');
  if (/^0\d{9}$/.test(digits)) return `+38${digits}`;
  if (/^380\d{9}$/.test(digits)) return `+${digits}`;
  return digits;
}

const registerSchema = yup.object({
  last_name: yup.string().trim().required('Введіть прізвище').max(50, 'Не більше 50 символів')
    .matches(NAME, 'Тільки літери, дефіс та апостроф'),
  first_name: yup.string().trim().required("Введіть ім'я").max(50, 'Не більше 50 символів')
    .matches(NAME, 'Тільки літери, дефіс та апостроф'),
  phone: yup.string().transform(cleanPhone).required('Введіть телефон')
    .matches(PHONE, 'Номер у форматі +380501112233'),
  email: yup.string().trim().lowercase().required('Введіть email').max(100, 'Не більше 100 символів')
    .matches(EMAIL, 'Перевірте email, наприклад name@gmail.com'),
  password: yup.string().required('Введіть пароль').min(8, 'Щонайменше 8 символів')
    .max(72, 'Не більше 72 символів')
    .matches(/\p{L}/u, 'Додайте хоча б одну літеру')
    .matches(/\d/, 'Додайте хоча б одну цифру')
    .test('not-email', 'Пароль не може збігатися з email', (value, context) => !value || value !== context.parent.email),
  password_repeat: yup.string().required('Повторіть пароль')
    .oneOf([yup.ref('password')], 'Паролі не збігаються'),
});

const loginSchema = yup.object({
  login: yup.string().trim().required('Введіть email'),
  password: yup.string().required('Введіть пароль'),
  remember: yup.string().default(''),
});

module.exports = { registerSchema, loginSchema };
