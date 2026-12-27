const OPEN_HOUR = 9;
const CLOSE_HOUR = 19;
const SUNDAY = 0;

const timeElement = document.querySelector('.clock__time');
const dateElement = document.querySelector('.clock__date');
const statusElement = document.querySelector('.clock__status');

function getStatus(now) {
  const isWorkDay = now.getDay() !== SUNDAY;
  const hour = now.getHours();

  if (isWorkDay && hour >= OPEN_HOUR && hour < CLOSE_HOUR) {
    return { isOpen: true, text: `Зараз відчинені, працюємо до ${CLOSE_HOUR}:00` };
  }
  if (isWorkDay && hour < OPEN_HOUR) {
    return { isOpen: false, text: `Зачинено, відчинимось сьогодні о ${OPEN_HOUR}:00` };
  }
  // у суботу ввечері відчиняємось тільки в понеділок
  const isSaturday = now.getDay() === 6;
  return { isOpen: false, text: `Зачинено, відчинимось ${isSaturday ? 'в понеділок' : 'завтра'} о ${OPEN_HOUR}:00` };
}

function updateClock() {
  // київський час, де б не був відвідувач
  const now = new Date(new Date().toLocaleString('en-US', { timeZone: 'Europe/Kiev' }));
  const status = getStatus(now);

  timeElement.textContent = now.toLocaleTimeString('uk-UA');
  dateElement.textContent = now.toLocaleDateString('uk-UA', { weekday: 'long', day: 'numeric', month: 'long' });
  statusElement.textContent = status.text;
  statusElement.classList.toggle('clock__status--open', status.isOpen);
}

updateClock();
setInterval(updateClock, 1000);
