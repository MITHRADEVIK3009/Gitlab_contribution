// randomHashMock.js

let seed = 0;

// this will determinsitically generate a hash based on the seed
// this is useful for testing and in particular for snapshot testing
function generateHashFromSeed() {
  const a = 1664525;
  const c = 1013904223;
  const m = 2 ** 32;

  let hash = '';
  let value = seed;

  for (let i = 0; i < 8; i += 1) {
    value = (a * value + c) % m;
    const hexPart = value.toString(16).padStart(8, '0');
    hash += hexPart;
  }

  return hash;
}

export const mockRandomHash = jest.fn((chars = 32) => {
  seed += 1;
  const hash = generateHashFromSeed();
  return hash.slice(0, chars);
});

export function clearRandomHashMock() {
  seed = 0;
  mockRandomHash.mockClear();
}
