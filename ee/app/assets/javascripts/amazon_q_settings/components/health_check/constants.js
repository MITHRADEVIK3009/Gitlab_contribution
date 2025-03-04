import { __, s__ } from '~/locale';

export const HealthCheckStatus = {
  PASSED: 'PASSED',
  FAILED: 'FAILED',
  INCOMPLETE: 'INCOMPLETE',
  ERROR: 'ERROR',
};

export const AMAZONQ_HEALTH_CHECK_CATEGORIES = [
  {
    values: ['GITLAB_OUTBOUND'],
    title: __('Gitlab outbound'),
    description: s__('AmazonQ|GitLab instance can successfully connect to the AI Gateway.'),
  },
  {
    values: ['ROLE_AUTHORIZATION'],
    title: __('Role authorization'),
    description: s__(
      'AmazonQ|IAM roles and IdP are correctly configured with the necessary permissions to access Amazon Q services.',
    ),
  },
  {
    values: ['GITLAB_INBOUND'],
    title: __('Gitlab inbound'),
    description: s__('AmazonQ|Amazon Q can successfully communicate with your GitLab instance.'),
  },
  {
    values: ['GITLAB_OAUTH_CONNECTION_VALID'],
    title: __('Credential validity'),
    description: s__('AmazonQ|Stored credentials are active and valid.'),
  },
];
