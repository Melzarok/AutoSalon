// показуємо моделі тільки вибраної марки
const brandSelect = document.querySelector('.search [name="brand"]');
const modelSelect = document.querySelector('.search [name="model"]');
const allGroups = [...modelSelect.querySelectorAll('optgroup')];

function showModels() {
  const brand = brandSelect.value;
  const selectedModel = modelSelect.value;

  allGroups.forEach((group) => group.remove());
  allGroups
    .filter((group) => brand === '' || group.label === brand)
    .forEach((group) => modelSelect.append(group));

  modelSelect.value = selectedModel;
  if (modelSelect.selectedIndex === -1) modelSelect.value = '';
}

brandSelect.addEventListener('change', showModels);
showModels();
