// cookie: favorites=1,5,10
const YEAR = 60 * 60 * 24 * 365;
const counter = document.querySelector('.header__count');

function readFavorites() {
  const cookie = document.cookie.split('; ').find((item) => item.startsWith('favorites='));
  if (!cookie) return [];
  return decodeURIComponent(cookie.split('=')[1]).split(',').filter(Boolean);
}

function saveFavorites(ids) {
  document.cookie = `favorites=${encodeURIComponent(ids.join(','))}; path=/; max-age=${YEAR}; samesite=lax`;
  counter.textContent = ids.length;
  counter.hidden = ids.length === 0;
}

function toggleFavorite(button) {
  const { id } = button.dataset;
  const ids = readFavorites();
  const isAdded = !ids.includes(id);

  saveFavorites(isAdded ? [...ids, id] : ids.filter((item) => item !== id));

  button.setAttribute('aria-pressed', isAdded);
  button.querySelector('i').className = isAdded ? 'bi bi-heart-fill' : 'bi bi-heart';

  // на сторінці «Обране» картку прибираємо одразу
  if (!isAdded && document.querySelector('.favorites-page')) {
    button.closest('.car-card').remove();
    if (!document.querySelector('.car-card')) window.location.reload();
  }
}

document.addEventListener('click', (event) => {
  const button = event.target.closest('.fav');
  if (button) toggleFavorite(button);
});
