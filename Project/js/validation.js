// на сервері перевіряємо ще раз, див. validators

const NAME = /^[\p{L}'’ʼ -]+$/u;
const EMAIL = /^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/;
const PHONE = /^(\+?38)?0\d{9}$/; // +380501112233 або 0501112233

function checkName(value) {
  if (value === '') return 'Заповніть поле';
  if (!NAME.test(value)) return 'Тільки літери, дефіс та апостроф';
  return '';
}

const rules = {
  last_name: checkName,
  first_name: checkName,

  phone(value) {
    if (value === '') return 'Введіть телефон';
    const digits = value.replace(/[\s()-]/g, '');
    return PHONE.test(digits) ? '' : 'Номер у форматі +380501112233';
  },

  email(value) {
    if (value === '') return 'Введіть email';
    return EMAIL.test(value) ? '' : 'Перевірте email, наприклад name@gmail.com';
  },

  login(value) {
    return value === '' ? 'Введіть email' : '';
  },

  password(value, form) {
    if (value === '') return 'Введіть пароль';
    // на вході складність пароля не перевіряємо
    if (!form.elements.password_repeat) return '';
    if (value.length < 8) return 'Щонайменше 8 символів';
    if (!/\p{L}/u.test(value)) return 'Додайте хоча б одну літеру';
    if (!/\d/.test(value)) return 'Додайте хоча б одну цифру';
    if (value === form.elements.email.value.trim()) return 'Пароль не може збігатися з email';
    return '';
  },

  password_repeat(value, form) {
    if (value === '') return 'Повторіть пароль';
    return value === form.elements.password.value ? '' : 'Паролі не збігаються';
  },

  id_car(value) {
    return value === '' ? 'Виберіть авто' : '';
  },

  preferred_date(value, form) {
    const isTestDrive = form.elements.request_type.value === 'test_drive';
    if (value === '') return isTestDrive ? 'Виберіть дату тест-драйву' : '';
    return value < form.elements.preferred_date.min ? 'Дата вже минула' : '';
  },
};

function validateField(input, form) {
  const value = input.type === 'password' ? input.value : input.value.trim();
  const error = rules[input.name](value, form);

  input.classList.toggle('field__control--error', error !== '');
  input.closest('.field').querySelector('.field__error').textContent = error;
  return error === '';
}

document.querySelectorAll('form[data-validate]').forEach((form) => {
  const inputs = [...form.elements].filter((input) => rules[input.name]);

  inputs.forEach((input) => {
    input.addEventListener('change', () => validateField(input, form));
    input.addEventListener('input', () => {
      if (input.classList.contains('field__control--error')) validateField(input, form);
    });
  });

  form.addEventListener('submit', (event) => {
    const wrongInputs = inputs.filter((input) => !validateField(input, form));

    if (wrongInputs.length > 0) {
      event.preventDefault();
      wrongInputs[0].focus();
    }
  });
});
