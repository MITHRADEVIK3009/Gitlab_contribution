import {
    formatListIssues,
    formatListsPageInfo,
    fullBoardId,
} from '~/boards/boards_util';
import { WORKSPACE_GROUP, WORKSPACE_PROJECT } from '~/issues/constants';
import listsIssuesQuery from '~/boards/graphql/lists_issues.query.graphql';
import { defaultClient as gqlClient } from '~/graphql_shared/issuable_client';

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