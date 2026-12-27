const express = require('express');
const bcrypt = require('bcryptjs');
const users = require('../db/users');
const validate = require('../middlewares/validate');
const { sendWelcomeMail } = require('../services/mail');
const { registerSchema, loginSchema } = require('../validators/auth');

const router = express.Router();
const MONTH = 1000 * 60 * 60 * 24 * 30;

// після входу видаємо новий id сесії
function startSession(req, user) {
  const returnTo = req.session.returnTo;

  return new Promise((resolve, reject) => {
    req.session.regenerate((err) => {
      if (err) {
        reject(err);
        return;
      }
      req.session.user = user;
      resolve(returnTo);
    });
  });
}

router.get('/register', (req, res) => {
  if (req.session.user) {
    res.redirect('/');
    return;
  }
  res.render('register', { title: 'Реєстрація', values: {}, errors: {} });
});

router.post('/register', validate(registerSchema), async (req, res) => {
  const { values, errors } = req;

  if (req.isValid && (await users.findByLogin(values.email))) {
    errors.email = 'Користувач з таким email уже зареєстрований';
  }

  // такий клієнт уже є в салоні, телефон має збігатися
  const client = Object.keys(errors).length === 0 ? await users.findClientByEmail(values.email) : null;
  if (client && client.phone !== values.phone) {
    errors.phone = 'Ви вже клієнт салону. Вкажіть телефон, який залишали менеджеру';
  }

  if (Object.keys(errors).length > 0) {
    res.status(400).render('register', { title: 'Реєстрація', values, errors });
    return;
  }

  const passwordHash = await bcrypt.hash(values.password, 10);
  if (client) {
    await users.createUserForClient(client.id_client, values.email, passwordHash);
  } else {
    await users.createClientWithUser({
      last_name: values.last_name,
      first_name: values.first_name,
      phone: values.phone,
      email: values.email,
      passwordHash,
    });
  }

  const user = await users.findByLogin(values.email);
  const returnTo = await startSession(req, {
    id: user.id_user,
    role: 'client',
    idClient: user.id_client,
    name: user.first_name,
  });
  // лист не чекаємо, реєстрація не повинна від нього залежати
  sendWelcomeMail(user.first_name, values.email).catch((err) => {
    console.error('Лист не надіслано:', err.message);
  });

  req.session.message = 'Ви зареєстровані. Вітаємо в AutoSalon!';
  res.redirect(returnTo && !returnTo.startsWith('/admin') ? returnTo : '/cabinet');
});

router.get('/login', (req, res) => {
  if (req.session.user) {
    res.redirect('/');
    return;
  }
  res.render('login', { title: 'Вхід', values: {}, errors: {} });
});

function getLoginError(user, passwordIsRight) {
  // спеціально не пишемо, що саме неправильно
  if (!user || !passwordIsRight) return 'Неправильний email або пароль';
  if (!user.is_active) return 'Обліковий запис заблоковано';
  if (!['client', 'admin'].includes(user.role)) return 'Цей обліковий запис працює тільки в програмі салону';
  return null;
}

router.post('/login', validate(loginSchema), async (req, res) => {
  const { values, errors } = req;
  let user = null;

  if (req.isValid) {
    user = await users.findByLogin(values.login);
    const passwordIsRight = user ? await bcrypt.compare(values.password, user.password_hash) : false;
    const error = getLoginError(user, passwordIsRight);
    if (error) errors.form = error;
  }

  if (Object.keys(errors).length > 0) {
    res.status(400).render('login', { title: 'Вхід', values: { login: values.login, remember: values.remember }, errors });
    return;
  }

  const returnTo = await startSession(req, {
    id: user.id_user,
    role: user.role,
    idClient: user.id_client,
    name: user.first_name || user.login,
  });
  if (values.remember === 'on') req.session.cookie.maxAge = MONTH;

  // returnTo - сторінка, з якої відправили на вхід
  const isAdmin = user.role === 'admin';
  const canReturn = returnTo && returnTo.startsWith('/admin') === isAdmin;
  const homePage = isAdmin ? '/admin' : '/cabinet';
  res.redirect(canReturn ? returnTo : homePage);
});

router.post('/logout', (req, res, next) => {
  req.session.destroy((err) => {
    if (err) {
      next(err);
      return;
    }
    res.clearCookie('autosalon.sid');
    res.redirect('/');
  });
});

module.exports = router;
