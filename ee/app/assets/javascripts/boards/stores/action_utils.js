import {
    formatListIssues,
    formatListsPageInfo,
    fullBoardId,
} from '~/boards/boards_util';
import {
  EpicFilterType,
  DEFAULT_BOARD_LIST_ITEMS_SIZE,
} from 'ee_else_ce/boards/constants';
import listsIssuesQuery from '~/boards/graphql/lists_issues.query.graphql';
import { WORKSPACE_GROUP, WORKSPACE_PROJECT } from '~/issues/constants';
import { defaultClient as gqlClient } from '~/graphql_shared/issuable_client';
import { fetchPolicies } from '~/lib/graphql';
import {
  fullEpicBoardId,
  formatListEpics,
  formatEpicListsPageInfo,
} from '../boards_util';
import listsEpicsQuery from '../graphql/lists_epics.query.graphql';
import listsEpicsWithColorQuery from '../graphql/lists_epics_with_color.query.graphql';

import * as types from './mutation_types';

export const fetchAndFormatListIssues = (state, { fetchPolicy, ...extraVariables }) => {
    const { fullPath, boardId, boardType, filterParams } = state;
  
    const variables = {
      fullPath,
      boardId: fullBoardId(boardId),
      filters: { ...filterParams },
      isGroup: boardType === WORKSPACE_GROUP,
      isProject: boardType === WORKSPACE_PROJECT,
      ...extraVariables,
    };
  
    return gqlClient
      .query({
        query: listsIssuesQuery,
        context: {
          isSingleRequest: true,
        },
        variables,
        fetchPolicy,
      })
      .then(({ data }) => {
        const { lists } = data[boardType].board;
        return { listItems: formatListIssues(lists), listPageInfo: formatListsPageInfo(lists) };
      });
  };

  
const fetchAndFormatListEpics = (state, { fetchPolicy, ...extraVariables }) => {
  const { fullPath, boardId, filterParams } = state;

  const variables = {
    fullPath,
    boardId: fullEpicBoardId(boardId),
    filters: { ...filterParams },
    ...extraVariables,
  };

  const query = gon?.features?.epicColorHighlight ? listsEpicsWithColorQuery : listsEpicsQuery;

  return gqlClient
    .query({
      query,
      context: {
        isSingleRequest: true,
      },
      variables,
      fetchPolicy,
    })
    .then(({ data }) => {
      const { lists } = data.group.board;
      return { listItems: formatListEpics(lists), listPageInfo: formatEpicListsPageInfo(lists) };
    });
};

export const fetchItemsForList = (
    { state, commit, getters },
    { listId, fetchNext = false, noEpicIssues = false },
  ) => {
    if (!listId) return null;

    commit(types.REQUEST_ITEMS_FOR_LIST, { listId, fetchNext });

    const { epicId, ...filterParams } = state.filterParams;

    if (noEpicIssues && epicId !== undefined) {
      return null;
    }

    const variables = {
      id: listId,
      filters: noEpicIssues
        ? { ...filterParams, epicWildcardId: EpicFilterType.none.toUpperCase() }
        : { ...filterParams, epicId },
      after: fetchNext ? state.pageInfoByListId[listId].endCursor : undefined,
      first: DEFAULT_BOARD_LIST_ITEMS_SIZE,
      ...(!fetchNext ? { fetchPolicy: fetchPolicies.NO_CACHE } : {}),
    };

    if (getters.isEpicBoard) {
      return fetchAndFormatListEpics(state, variables)
        .then(({ listItems, listPageInfo }) => {
          commit(types.RECEIVE_ITEMS_FOR_LIST_SUCCESS, {
            listItems,
            listPageInfo,
            listId,
            noEpicIssues,
          });
        })
        .catch(() => commit(types.RECEIVE_ITEMS_FOR_LIST_FAILURE, listId));
    }

    return fetchAndFormatListIssues(state, variables)
      .then(({ listItems, listPageInfo }) => {
        commit(types.RECEIVE_ITEMS_FOR_LIST_SUCCESS, {
          listItems,
          listPageInfo,
          listId,
          noEpicIssues,
        });
      })
      .catch(() => commit(types.RECEIVE_ITEMS_FOR_LIST_FAILURE, listId));
  };