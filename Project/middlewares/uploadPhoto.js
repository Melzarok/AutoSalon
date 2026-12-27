const fs = require('fs/promises');
const path = require('path');
const multer = require('multer');

const upload = multer({
  storage: multer.memoryStorage(),
  limits: { fileSize: 5 * 1024 * 1024 },
}).single('photo');

// дивимось на перші байти, бо розширення можна підробити
function getExtension(buffer) {
  if (buffer.subarray(0, 3).toString('hex') === 'ffd8ff') return 'jpg';
  if (buffer.subarray(0, 4).toString('hex') === '89504e47') return 'png';
  if (buffer.subarray(0, 4).toString() === 'RIFF' && buffer.subarray(8, 12).toString() === 'WEBP') return 'webp';
  return null;
}

function uploadPhoto(req, res, next) {
  upload(req, res, (err) => {
    if (err && err.code !== 'LIMIT_FILE_SIZE') {
      next(err);
      return;
    }
    if (err) req.photoError = 'Файл завеликий, потрібно до 5 МБ';
    if (req.file && !getExtension(req.file.buffer)) req.photoError = 'Потрібне фото JPG, PNG або WEBP';
    next();
  });
}

// "BMW 3 Series" -> bmw-3-series.jpg
async function savePhoto(file, title) {
  const slug = title.toLowerCase().replace(/[^a-z0-9]+/g, '-').replace(/^-|-$/g, '');
  const name = `${slug || Date.now()}.${getExtension(file.buffer)}`;
  const folder = path.join(__dirname, '..', 'image', 'models');

  await fs.mkdir(folder, { recursive: true });
  await fs.writeFile(path.join(folder, name), file.buffer);
  return `image/models/${name}`;
}

module.exports = { uploadPhoto, savePhoto };
