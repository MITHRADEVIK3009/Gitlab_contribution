import { OPERATORS_IS } from '~/vue_shared/components/filtered_search_bar/constants';
import BaseToken from '~/vue_shared/components/filtered_search_bar/tokens/base_token.vue';
import { PARAM_KEY_PROJECT, I18N_PROJECT } from '../../constants';

export const projectTokenConfig = {
  icon: 'project',
  title: I18N_PROJECT,
  type: PARAM_KEY_PROJECT,
  token: BaseToken,
  operators: OPERATORS_IS,
};
