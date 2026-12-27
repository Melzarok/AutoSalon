const nodemailer = require('nodemailer');

let transporter = null;

// тестова пошта: лист нікуди не йде, посилання на нього буде в консолі
async function getTransporter() {
  if (!transporter) {
    const account = await nodemailer.createTestAccount();
    transporter = nodemailer.createTransport({
      host: account.smtp.host,
      port: account.smtp.port,
      secure: account.smtp.secure,
      auth: { user: account.user, pass: account.pass },
    });
  }
  return transporter;
}

async function sendWelcomeMail(name, email) {
  const mailer = await getTransporter();
  const info = await mailer.sendMail({
    from: '"AutoSalon" <info@autosalon.example>',
    to: email,
    subject: 'Реєстрація в AutoSalon',
    text:
      `Вітаємо, ${name}!\n\n` +
      'Ви зареєструвалися на сайті AutoSalon.\n' +
      `Email для входу: ${email}\n\n` +
      'У кабінеті можна записатися на тест-драйв і стежити за своїми заявками.\n\n' +
      'AutoSalon, м. Харків, просп. Науки, 14, +38 (057) 700-12-34',
  });

  console.log(`Лист для ${email}: ${nodemailer.getTestMessageUrl(info)}`);
}

module.exports = { sendWelcomeMail };
