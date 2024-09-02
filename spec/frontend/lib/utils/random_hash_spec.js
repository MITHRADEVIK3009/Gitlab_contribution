import { randomHash } from '~/lib/utils/random_hash'; // Adjust the import path as needed

describe('randomHash', () => {
  it('returns a string of the default length (32) when no argument is provided', () => {
    const hash = randomHash();
    expect(typeof hash).toBe('string');
    expect(hash).toHaveLength(32);
  });

  it('returns a string of the specified length', () => {
    expect(randomHash(10)).toHaveLength(10);
    expect(randomHash(20)).toHaveLength(20);
  });

  it('returns an empty string when length is 0 or negative', () => {
    expect(randomHash(0)).toBe('');
    expect(randomHash(-5)).toBe('');
  });

  it('returns only hexadecimal characters', () => {
    const hash = randomHash(50);
    expect(hash).toMatch(/^[0-9a-f]+$/);
  });

  it('generates different hashes on successive calls', () => {
    const hash1 = randomHash();
    const hash2 = randomHash();
    expect(hash1).not.toBe(hash2);
  });
});
