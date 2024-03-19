/**
 * @param {Object} data - The data object from which to extract the payload.
 * @returns {Any} The extracted payload or null if the data object is empty.
 */
export const getPayload = (data) => {
  if (!data) return null;

  const keys = Object.keys(data);
  if (keys[0] === '__typename') return data[keys[1]];

  return data[keys[0]];
};
