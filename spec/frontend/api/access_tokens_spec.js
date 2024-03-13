import MockAdapter from 'axios-mock-adapter';
import { HTTP_STATUS_OK } from '~/lib/utils/http_status';
import axios from '~/lib/utils/axios_utils';
import { DEFAULT_PER_PAGE } from '~/api';
import {
  projectAccessTokens,
  revokeProjectAccessToken,
  groupAccessTokens,
  revokeGroupAccessToken,
} from '~/api/access_tokens';

describe('~/api/access_tokens', () => {
  let axiosMock;

  beforeEach(() => {
    axiosMock = new MockAdapter(axios);

    window.gon = { api_version: 'v4' };
  });

  afterEach(() => {
    axiosMock.restore();
    axiosMock.resetHistory();
  });

  describe('projectAccessTokens', () => {
    it('calls correct URL with required project id', async () => {
      const expectedUrl = '/api/v4/projects/3/access_tokens.json';
      axiosMock.onGet(expectedUrl).replyOnce(HTTP_STATUS_OK);

      await projectAccessTokens({ id: 3 });

      const { url, params } = axiosMock.history.get[0];
      expect(url).toBe(expectedUrl);
      expect(params).toMatchObject(expect.objectContaining({ id: 3, per_page: DEFAULT_PER_PAGE }));
    });

    it('calls correct URL with required project id and all passed query parameters', async () => {
      const expectedUrl = '/api/v4/projects/3/access_tokens.json';
      axiosMock.onGet(expectedUrl).replyOnce(HTTP_STATUS_OK);

      await projectAccessTokens({ id: 3, someAnotherProp1: 1, someAnotherProp2: 2 });

      const { url, params } = axiosMock.history.get[0];
      expect(url).toBe(expectedUrl);
      expect(params).toMatchObject(
        expect.objectContaining({
          id: 3,
          per_page: DEFAULT_PER_PAGE,
          someAnotherProp1: 1,
          someAnotherProp2: 2,
        }),
      );
    });
  });

  describe('revokeProjectAccessToken', () => {
    it('calls correct URL with required project id and token id', async () => {
      const expectedUrl = '/api/v4/projects/3/access_tokens/7';
      axiosMock.onDelete(expectedUrl).replyOnce(HTTP_STATUS_OK);
      jest.spyOn(axios, 'delete');

      await revokeProjectAccessToken({ id: 3, tokenId: 7 });

      const { url } = axiosMock.history.delete[0];
      expect(axios.delete).toHaveBeenCalled();
      expect(url).toBe(expectedUrl);
    });
  });

  describe('groupAccessTokens', () => {
    it('calls correct URL with required group id', async () => {
      const expectedUrl = '/api/v4/groups/10/access_tokens.json';
      axiosMock.onGet(expectedUrl).replyOnce(HTTP_STATUS_OK);

      await groupAccessTokens({ id: 10 });

      const { url, params } = axiosMock.history.get[0];
      expect(url).toBe(expectedUrl);
      expect(params).toMatchObject(expect.objectContaining({ id: 10, per_page: DEFAULT_PER_PAGE }));
    });

    it('calls correct URL with required group id and all passed query parameters', async () => {
      const expectedUrl = '/api/v4/groups/10/access_tokens.json';
      axiosMock.onGet(expectedUrl).replyOnce(HTTP_STATUS_OK);

      await groupAccessTokens({ id: 10, someAnotherProp1: 1, someAnotherProp2: 2 });

      const { url, params } = axiosMock.history.get[0];
      expect(url).toBe(expectedUrl);
      expect(params).toMatchObject(
        expect.objectContaining({
          id: 10,
          per_page: DEFAULT_PER_PAGE,
          someAnotherProp1: 1,
          someAnotherProp2: 2,
        }),
      );
    });
  });

  describe('revokeGroupAccessToken', () => {
    it('calls correct URL with required group id and token id', async () => {
      const expectedUrl = '/api/v4/groups/10/access_tokens/17';
      axiosMock.onDelete(expectedUrl).replyOnce(HTTP_STATUS_OK);
      jest.spyOn(axios, 'delete');

      await revokeGroupAccessToken({ id: 10, tokenId: 17 });

      const { url } = axiosMock.history.delete[0];
      expect(axios.delete).toHaveBeenCalled();
      expect(url).toBe(expectedUrl);
    });
  });
});
