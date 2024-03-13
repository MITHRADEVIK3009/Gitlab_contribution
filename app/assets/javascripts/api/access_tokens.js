import { DEFAULT_PER_PAGE } from '~/api';
import axios from '../lib/utils/axios_utils';
import { buildApiUrl } from './api_utils';

const PROJECT_TOKENS = '/api/:version/projects/:id/access_tokens.json';
const PROJECT_TOKEN = '/api/:version/projects/:id/access_tokens/:token_id';
const GROUP_TOKENS = '/api/:version/groups/:id/access_tokens.json';
const GROUP_TOKEN = '/api/:version/groups/:id/access_tokens/:token_id';

export function projectAccessTokens(params) {
  const url = buildApiUrl(PROJECT_TOKENS).replace(':id', params.id);

  return axios.get(url, { params: { per_page: DEFAULT_PER_PAGE, ...params } });
}

export function revokeProjectAccessToken({ id, tokenId }) {
  const url = buildApiUrl(PROJECT_TOKEN).replace(':id', id).replace(':token_id', tokenId);

  return axios.delete(url);
}

export function groupAccessTokens(params) {
  const url = buildApiUrl(GROUP_TOKENS).replace(':id', params.id);

  return axios.get(url, { params: { per_page: DEFAULT_PER_PAGE, ...params } });
}

export function revokeGroupAccessToken({ id, tokenId }) {
  const url = buildApiUrl(GROUP_TOKEN).replace(':id', id).replace(':token_id', tokenId);

  return axios.delete(url);
}
