import { __, s__ } from '~/locale';

export const HealthCheckStatus = {
  PASSED: 'PASSED',
  FAILED: 'FAILED',
  INCOMPLETE: 'INCOMPLETE',
  ERROR: 'ERROR',
};

export const AMAZONQ_HEALTH_CHECK_CATEGORIES = [
  {
    key: 'gitlab-outbound',
    values: ['GITLAB_OUTBOUND'],
    title: __('GitLab outbound'),
    description: s__(
      'AmazonQ|Verifies that your GitLab instance can successfully connect to the AI gateway.',
    ),
  },
  {
    key: 'role-authorization',
    values: ['ROLE_AUTHORIZATION'],
    title: __('Role authorization'),
    description: s__(
      'AmazonQ|Verifies if IAM roles and IdP are correctly configured with the necessary permissions to access Amazon Q services.',
    ),
  },
  {
    key: 'gitlab-inbound',
    values: ['GITLAB_INBOUND'],
    title: __('GitLab inbound'),
    description: s__(
      'AmazonQ|Verifies that Amazon Q can successfully communicate with your GitLab instance.',
    ),
  },
  {
    key: 'gitlab-oauth-connection-valid',
    values: ['GITLAB_OAUTH_CONNECTION_VALID'],
    title: __('Credential validity'),
    description: s__('AmazonQ|Verifies that stored credentials are active and valid.'),
  },
];
