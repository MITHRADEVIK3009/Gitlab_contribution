import { s__ } from '~/locale';
import { HealthCheckStatus } from './constants';

const DATA = {
  steps: [
    {
      key: 'GITLAB_OUTBOUND',
      value: {
        status: HealthCheckStatus.PASSED,
        message: s__(
          'AmazonQ|The request was successfully transmitted from your GitLab instance to the AI gateway.',
        ),
      },
    },
    {
      key: 'ROLE_AUTHORIZATION',
      value: {
        status: HealthCheckStatus.PASSED,
        message: s__('AmazonQ|IAM permissions validated successfully.'),
      },
    },
    {
      key: 'GITLAB_INBOUND',
      value: {
        status: HealthCheckStatus.PASSED,
        message: s__(
          'AmazonQ|Amazon Q successfully received the callback request from your GitLab instance',
        ),
      },
    },
    {
      key: 'GITLAB_OAUTH_CONNECTION_VALID',
      value: {
        status: HealthCheckStatus.FAILED,
        message: s__(
          'AmazonQ|The GitLab instance can be reached but the credentials stored in Amazon Q are not valid. Please disconnect and start over.',
        ),
      },
    },
  ],
};

export const fetchHealthCheck = () => {
  return new Promise((resolve) => {
    setTimeout(() => {
      resolve(DATA);
    }, 2000);
  });
};
