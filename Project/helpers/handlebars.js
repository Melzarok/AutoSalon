module.exports = {
  // з бази приходить число, а з форми рядок
  eq(a, b) {
    return String(a ?? '') === String(b ?? '');
  },

  includes(list, value) {
    return Array.isArray(list) && list.includes(value);
  },
};
