import { getPayload } from '~/helpers/payload_helper';

describe('payload_helper', () => {
  describe('getPayload', () => {
    it('returns the first key value if __typename is not present', () => {
      const data = { app: 'gitlab', version: '2.22.0' };
      expect(getPayload(data)).toBe('gitlab');
    });

    it('returns the second key value if __typename is present as the first key', () => {
      const data = { __typename: 'metric', app: 'gitlab' };
      expect(getPayload(data)).toBe('gitlab');
    });

    it('returns null if data is null', () => {
      const data = null;
      expect(getPayload(data)).toBeNull();
    });
  });
});
