import { HealthCheckStatus } from '../../../../../app/assets/javascripts/amazon_q_settings/components/health_check/constants';

export const MOCK_AMAZON_Q_PASS_RESULT = {
  steps: [
    {
      key: 'GITLAB_OUTBOUND',
      value: {
        status: HealthCheckStatus.PASSED,
        message:
          'The request was successfully transmitted from your GitLab instance to the AI Gateway.',
      },
    },
    {
      key: 'ROLE_AUTHORIZATION',
      value: {
        status: HealthCheckStatus.PASSED,
        message: 'No IAM permission issues were encountered during this request.',
      },
    },
    {
      key: 'GITLAB_INBOUND',
      value: {
        status: HealthCheckStatus.PASSED,
        message:
          'Amazon Q successfully received the callback request from the your GitLab instance.',
      },
    },
    {
      key: 'GITLAB_OAUTH_CONNECTION_VALID',
      value: {
        status: HealthCheckStatus.PASSED,
        message: 'Credentials stored in Amazon Q are currently valid and functioning correctly.',
      },
    },
  ],
};

export const MOCK_AMAZON_Q_FAIL_RESULT = {
  steps: [
    {
      key: 'GITLAB_OUTBOUND',
      value: {
        status: HealthCheckStatus.PASSED,
        message:
          'The request was successfully transmitted from your GitLab instance to the AI Gateway.',
      },
    },
    {
      key: 'ROLE_AUTHORIZATION',
      value: {
        status: HealthCheckStatus.PASSED,
        message: 'No IAM permission issues were encountered during this request.',
      },
    },
    {
      key: 'GITLAB_INBOUND',
      value: {
        status: HealthCheckStatus.FAILED,
        message: 'Failed to run',
      },
    },
    {
      key: 'GITLAB_OAUTH_CONNECTION_VALID',
      value: {
        status: HealthCheckStatus.INCOMPLETE,
        message: 'Unable to step. Resolve the failed steps and try again.',
      },
    },
  ],
};

export const MOCK_AMAZON_Q_ERROR_RESULT = {
  steps: [
    {
      key: 'GITLAB_OUTBOUND',
      value: {
        status: HealthCheckStatus.PASSED,
        message:
          'The request was successfully transmitted from your GitLab instance to the AI Gateway.',
      },
    },
    {
      key: 'ROLE_AUTHORIZATION',
      value: {
        status: HealthCheckStatus.PASSED,
        message: 'No IAM permission issues were encountered during this request.',
      },
    },
    {
      key: 'GITLAB_INBOUND',
      value: {
        status: HealthCheckStatus.ERROR,
        message: 'Unable to run step. Throttled. Resolve the failed steps and try again.',
      },
    },
    {
      key: 'GITLAB_OAUTH_CONNECTION_VALID',
      value: {
        status: HealthCheckStatus.ERROR,
        message: 'Unable to run step. Throttled. Resolve the failed steps and try again.',
      },
    },
  ],
};
