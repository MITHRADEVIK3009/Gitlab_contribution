import { defaultClient as gqlClient } from '~/graphql_shared/issuable_client';
import {  WORKSPACE_GROUP, WORKSPACE_PROJECT } from '~/issues/constants';
import epicsSwimlanesQuery from '../graphql/epics_swimlanes.query.graphql';
import { fetchAndFormatListIssues } from './action_utils';

import * as types from './mutation_types';

export const fetchEpicsSwimlanes = ({ state, commit }, { fetchNext = false } = {}) => {
        const { fullPath, boardId, boardType, filterParams, epicsEndCursor } = state;

        if (fetchNext) {
            commit(types.REQUEST_MORE_EPICS);
        }

        const variables = {
            fullPath,
            boardId: `gid://gitlab/Board/${boardId}`,
            issueFilters: filterParams,
            isGroup: boardType === WORKSPACE_GROUP,
            isProject: boardType === WORKSPACE_PROJECT,
            after: fetchNext ? epicsEndCursor : undefined,
        };

        return gqlClient
        .query({
            query: epicsSwimlanesQuery,
            variables,
        })
        .then(({ data }) => {
            const { epics } = data[boardType].board;
            const epicsFormatted = epics.nodes;
            if (epicsFormatted) {
            commit(types.RECEIVE_EPICS_SUCCESS, {
                epics: epicsFormatted,
                canAdminEpic: epicsFormatted[0]?.userPermissions?.adminEpic,
                hasMoreEpics: epics.pageInfo?.hasNextPage,
                epicsEndCursor: epics.pageInfo?.endCursor,
            });
            }
        })
        .catch(() => commit(types.RECEIVE_SWIMLANES_FAILURE));
    }

export const fetchIssuesForEpic = ({ state, commit }, { id: epicId }) => {
        commit(types.REQUEST_ISSUES_FOR_EPIC, epicId);
        
        const { filterParams } = state;
        
        const variables = {
            filters: { ...filterParams, epicId },
        };
        
        return fetchAndFormatListIssues(state, variables)
            .then(({ listItems }) => {
            commit(types.RECEIVE_ISSUES_FOR_EPIC_SUCCESS, { ...listItems, epicId });
            })
            .catch(() => commit(types.RECEIVE_ISSUES_FOR_EPIC_FAILURE, epicId));
    }
