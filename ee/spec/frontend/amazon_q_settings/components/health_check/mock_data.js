import { HealthCheckStatus } from '../../../../../app/assets/javascripts/amazon_q_settings/lib/constants';

export const MOCK_AMAZON_Q_PASS_RESULT = {
  steps: [
    {
      key: 'GITLAB_OUTBOUND',
      value: {
        status: HealthCheckStatus.PASSED,
        message:
          'The request was successfully transmitted from your GitLab instance to the AI gateway.',
      },
    },
    {
      key: 'ROLE_AUTHORIZATION',
      value: {
        status: HealthCheckStatus.PASSED,
        message: 'IAM permissions validated successfully.',
      },
    },
    {
      key: 'GITLAB_INBOUND',
      value: {
        status: HealthCheckStatus.PASSED,
        message: 'Amazon Q successfully received the callback request from your GitLab instance.',
      },
    },
    {
      key: 'GITLAB_OAUTH_CONNECTION_VALID',
      value: {
        status: HealthCheckStatus.PASSED,
        message: 'Credentials stored in Amazon Q are valid and functioning correctly.',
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
          'The request was successfully transmitted from your GitLab instance to the AI gateway.',
      },
    },
    {
      key: 'ROLE_AUTHORIZATION',
      value: {
        status: HealthCheckStatus.PASSED,
        message: 'IAM permissions validated successfully.',
      },
    },
    {
      key: 'GITLAB_INBOUND',
      value: {
        status: HealthCheckStatus.FAILED,
        message:
          'Amazon Q could not call your GitLab instance. Please review your configuration and try again.',
      },
    },
    {
      key: 'GITLAB_OAUTH_CONNECTION_VALID',
      value: {
        status: HealthCheckStatus.INCOMPLETE,
        message: 'All steps did not finish. Please resolve the failed steps and try again.',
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
          'The request was successfully transmitted from your GitLab instance to the AI gateway.',
      },
    },
    {
      key: 'ROLE_AUTHORIZATION',
      value: {
        status: HealthCheckStatus.PASSED,
        message: 'IAM permissions validated successfully.',
      },
    },
    {
      key: 'GITLAB_INBOUND',
      value: {
        status: HealthCheckStatus.ERROR,
        message: 'All steps did not run. Please retry, or contact Support if the issue persists.',
      },
    },
    {
      key: 'GITLAB_OAUTH_CONNECTION_VALID',
      value: {
        status: HealthCheckStatus.ERROR,
        message: 'All steps did not run. Please retry, or contact Support if the issue persists.',
      },
    },
  ],
};
