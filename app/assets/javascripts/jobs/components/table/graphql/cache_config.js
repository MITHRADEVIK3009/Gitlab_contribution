import { isEqual } from 'lodash';
import { WATCHABLE_JOB_STATUS_TABS } from '../constants';

const isJobsCountByState = (input) => {
  // eslint-disable-next-line
  if (Object.keys(input) == 'statuses') {
    if (Object.keys(input).length === 1) {
      if (Array.isArray(input.statuses) && input.statuses.length === 3) {
        return (
          WATCHABLE_JOB_STATUS_TABS.find((o) => JSON.stringify(o) === JSON.stringify(input)) !==
          null
        );
      }
      return WATCHABLE_JOB_STATUS_TABS.indexOf(input.statuses) !== -1;
    }
  }
  return false;
};

export default {
  typePolicies: {
    Query: {
      fields: {
        jobs: {
          keyArgs: ['statuses'],
        },
      },
    },
    Project: {
      fields: {
        jobs: {
          keyArgs: false,
        },
      },
    },
    CiJobConnection: {
      merge(existing = {}, incoming, { args = {} }) {
        let nodes;

        const areNodesEqual = isEqual(existing.nodes, incoming.nodes);
        const statuses = Array.isArray(args.statuses) ? [...args.statuses] : args.statuses;
        const { pageInfo } = incoming;

        if (isJobsCountByState(args)) {
          return { count: incoming.count };
        }

        if (Object.keys(existing).length !== 0 && isEqual(existing?.statuses, args?.statuses)) {
          if (areNodesEqual) {
            if (incoming.pageInfo.hasNextPage) {
              nodes = [...existing.nodes, ...incoming.nodes];
            } else {
              nodes = [...incoming.nodes];
            }
          } else {
            if (!existing.pageInfo?.hasNextPage) {
              nodes = [...incoming.nodes];

              return {
                nodes,
                statuses,
                pageInfo,
                count: incoming.count,
              };
            }

            nodes = [...existing.nodes, ...incoming.nodes];
          }
        } else {
          nodes = [...incoming.nodes];
        }

        return {
          nodes,
          statuses,
          pageInfo,
          count: incoming.count,
        };
      },
    },
  },
};
