import { s__ } from '~/locale';

export const ROLLOUT_STRATEGY_ALL_USERS = 'default';
export const ROLLOUT_STRATEGY_PERCENT_ROLLOUT = 'gradualRolloutUserId';
export const ROLLOUT_STRATEGY_FLEXIBLE_ROLLOUT = 'flexibleRollout';
export const ROLLOUT_STRATEGY_USER_ID = 'userWithId';
export const ROLLOUT_STRATEGY_GITLAB_USER_LIST = 'gitlabUserList';

export const PERCENT_ROLLOUT_GROUP_ID = 'default';

export const ALL_ENVIRONMENTS_NAME = '*';

export const NEW_VERSION_FLAG = 'new_version_flag';
export const LEGACY_FLAG = 'legacy_flag';

export const EMPTY_PARAMETERS = { parameters: {}, userListId: undefined };

export const STRATEGY_SELECTIONS = [
  {
    value: ROLLOUT_STRATEGY_ALL_USERS,
    text: s__('FeatureFlags|All users'),
  },
  {
    value: ROLLOUT_STRATEGY_FLEXIBLE_ROLLOUT,
    text: s__('FeatureFlags|Percent rollout'),
  },
  {
    value: ROLLOUT_STRATEGY_PERCENT_ROLLOUT,
    text: s__('FeatureFlags|Percent of users'),
  },
  {
    value: ROLLOUT_STRATEGY_USER_ID,
    text: s__('FeatureFlags|User IDs'),
  },
  {
    value: ROLLOUT_STRATEGY_GITLAB_USER_LIST,
    text: s__('FeatureFlags|User List'),
  },
];

export const CONSTRAINT_OPERATOR_IN = 'IN';
export const CONSTRAINT_OPERATOR_NOT_IN = 'NOT_IN';

export const CONSTRAINT_OPERATOR_NUM_EQ = 'NUM_EQ';
export const CONSTRAINT_OPERATOR_NUM_GT = 'NUM_GT';
export const CONSTRAINT_OPERATOR_NUM_GTE = 'NUM_GTE';
export const CONSTRAINT_OPERATOR_NUM_LT = 'NUM_LT';
export const CONSTRAINT_OPERATOR_NUM_LTE = 'NUM_LTE';

export const CONSTRAINT_OPERATOR_DATE_AFTER = 'DATE_AFTER';
export const CONSTRAINT_OPERATOR_DATE_BEFORE = 'DATE_BEFORE';

export const CONSTRAINT_OPERATOR_STR_CONTAINS = 'STR_CONTAINS';
export const CONSTRAINT_OPERATOR_STR_ENDS_WITH = 'STR_ENDS_WITH';
export const CONSTRAINT_OPERATOR_STR_STARTS_WITH = 'STR_STARTS_WITH';

export const CONSTRAINT_OPERATOR_SELECTIONS = [
  {
    text: s__('FeatureFlags|Array operators'),
    options: [
      {
        value: CONSTRAINT_OPERATOR_IN,
        text: s__('FeatureFlags|Is in'),
      },
      {
        value: CONSTRAINT_OPERATOR_NOT_IN,
        text: s__('FeatureFlags|Is not in'),
      },
    ],
  },
  {
    text: s__('FeatureFlags|Numeric operators'),
    options: [
      {
        value: CONSTRAINT_OPERATOR_NUM_EQ,
        text: s__('FeatureFlags|Equal to'),
      },
      {
        value: CONSTRAINT_OPERATOR_NUM_GT,
        text: s__('FeatureFlags|Greater than'),
      },
      {
        value: CONSTRAINT_OPERATOR_NUM_GTE,
        text: s__('FeatureFlags|Greater than or equal to'),
      },
      {
        value: CONSTRAINT_OPERATOR_NUM_LT,
        text: s__('FeatureFlags|Less than'),
      },
      {
        value: CONSTRAINT_OPERATOR_NUM_LTE,
        text: s__('FeatureFlags|Less than or equal to'),
      },
    ],
  },
  {
    text: s__('FeatureFlags|Date operators'),
    options: [
      {
        value: CONSTRAINT_OPERATOR_DATE_BEFORE,
        text: s__('FeatureFlags|Before date'),
      },
      {
        value: CONSTRAINT_OPERATOR_DATE_AFTER,
        text: s__('FeatureFlags|After date'),
      },
    ],
  },
  {
    text: s__('FeatureFlags|String operators'),
    options: [
      {
        value: CONSTRAINT_OPERATOR_STR_CONTAINS,
        text: s__('FeatureFlags|Contains string'),
      },
      {
        value: CONSTRAINT_OPERATOR_STR_STARTS_WITH,
        text: s__('FeatureFlags|Starts with'),
      },
      {
        value: CONSTRAINT_OPERATOR_STR_ENDS_WITH,
        text: s__('FeatureFlags|Ends with'),
      },
    ],
  },
];
