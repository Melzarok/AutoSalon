document.querySelectorAll('form[data-confirm]').forEach((form) => {
  form.addEventListener('submit', (event) => {
    if (!window.confirm(form.dataset.confirm)) event.preventDefault();
  });
});

// кольори залежать від моделі, дата потрібна тільки для «Очікується»
const carForm = document.querySelector('.car-form');

if (carForm) {
  const { id_model: modelSelect, id_color: colorSelect, status: statusSelect } = carForm.elements;
  const allColors = [...colorSelect.querySelectorAll('option[data-models]')];
  const dateField = carForm.elements.arrival_date.closest('.field');

  const showColors = () => {
    const selectedColor = colorSelect.value;

    allColors.forEach((option) => option.remove());
    allColors
      .filter((option) => option.dataset.models.split(',').includes(modelSelect.value))
      .forEach((option) => colorSelect.append(option));

    colorSelect.value = selectedColor;
    if (colorSelect.selectedIndex === -1) colorSelect.value = '';
  };

  const showDate = () => {
    dateField.hidden = statusSelect.value !== 'expected';
  };

  modelSelect.addEventListener('change', showColors);
  statusSelect.addEventListener('change', showDate);
  showColors();
  showDate();
}
