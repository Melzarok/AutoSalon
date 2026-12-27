const passwordInput = document.querySelector('[name="password"]');
const showPassword = document.querySelector('#show-password');

showPassword.addEventListener('change', () => {
  passwordInput.type = showPassword.checked ? 'text' : 'password';
});
