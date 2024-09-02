export const randomHash = (length = 32) => {
  const characters = '0123456789abcdef';
  let result = '';

  for (let i = 0; i < length; i += 1) {
    const randomIndex = Math.floor(Math.random() * 16);
    result += characters[randomIndex];
  }

  return result;
};
