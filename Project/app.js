require('dotenv').config({ quiet: true });

const crypto = require('crypto');
const path = require('path');
const express = require('express');
const session = require('express-session');
const cookieParser = require('cookie-parser');
const { engine } = require('express-handlebars');

const helpers = require('./helpers/handlebars');
const loadMenu = require('./middlewares/loadMenu');
const loadUser = require('./middlewares/loadUser');
const loadFavorites = require('./middlewares/loadFavorites');
const { requireRole } = require('./middlewares/auth');
const { notFound, errorHandler } = require('./middlewares/errorHandler');
const homeRouter = require('./routes/home');
const catalogRouter = require('./routes/catalog');
const favoritesRouter = require('./routes/favorites');
const authRouter = require('./routes/auth');
const requestRouter = require('./routes/request');
const cabinetRouter = require('./routes/cabinet');
const adminRouter = require('./routes/admin');

const app = express();
const PORT = process.env.PORT || 3000;

app.engine('hbs', engine({ extname: '.hbs', defaultLayout: 'main', helpers }));
app.set('view engine', 'hbs');
app.set('views', path.join(__dirname, 'views'));

// сторінка сама оновлюється після збереження (npm run dev)
app.locals.isDev = process.env.NODE_ENV !== 'production';

app.use('/css', express.static(path.join(__dirname, 'css')));
app.use('/js', express.static(path.join(__dirname, 'js')));
app.use('/image', express.static(path.join(__dirname, 'image')));

app.use(express.urlencoded({ extended: false }));
app.use(cookieParser());

// сесії в пам'яті: після перезапуску сервера треба входити знову
app.use(
  session({
    name: 'autosalon.sid',
    secret: crypto.randomBytes(32).toString('hex'),
    resave: false,
    saveUninitialized: false,
    // без maxAge cookie зникає після закриття браузера
    cookie: { httpOnly: true, sameSite: 'lax' },
  })
);

app.use(loadMenu, loadUser, loadFavorites);

app.use('/', homeRouter);
app.use('/', authRouter);
app.use('/catalog', catalogRouter);
app.use('/favorites', favoritesRouter);
app.use('/request', requireRole('client'), requestRouter);
app.use('/cabinet', requireRole('client'), cabinetRouter);
app.use('/admin', requireRole('admin'), adminRouter);

app.use(notFound);
app.use(errorHandler);

app.listen(PORT, () => {
  console.log(`Сайт запущено: http://localhost:${PORT}`);
});
