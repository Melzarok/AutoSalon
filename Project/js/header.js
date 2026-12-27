// ховаємо шапку при прокрутці вниз
const header = document.querySelector('.header');
const menuToggle = document.querySelector('#menu-toggle');
let lastScroll = window.scrollY;

window.addEventListener('scroll', () => {
  const scroll = window.scrollY;
  const goesDown = scroll > lastScroll && scroll > header.offsetHeight;

  // відкрите меню не ховаємо
  header.classList.toggle('header--hidden', goesDown && !menuToggle.checked);
  lastScroll = scroll;
});
