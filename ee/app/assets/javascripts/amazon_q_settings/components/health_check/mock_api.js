import { s__ } from '~/locale';
import { HealthCheckStatus } from './constants';

const DATA = {
  steps: [
    {
      key: 'GITLAB_OUTBOUND',
      value: {
        status: HealthCheckStatus.PASSED,
        message: s__(
          'AmazonQ|The request was successfully transmitted from your GitLab instance to the AI Gateway.',
        ),
      },
    },
    {
      key: 'ROLE_AUTHORIZATION',
      value: {
        status: HealthCheckStatus.PASSED,
        message: s__('AmazonQ|No IAM permission issues were encountered during this request.'),
      },
    },
    {
      key: 'GITLAB_INBOUND',
      value: {
        status: HealthCheckStatus.ERROR,
        message: s__('AmazonQ|Failed to run.'),
      },
    },
    {
      key: 'GITLAB_OAUTH_CONNECTION_VALID',
      value: {
        status: HealthCheckStatus.ERROR,
        message: s__('AmazonQ|Unable to run. Resolve failures above.'),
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
