import {
    ListType,
    inactiveId,
    flashAnimationDuration,
    ISSUABLE,
    titleQueries,
    subscriptionQueries,
    deleteListQueries,
    listsQuery,
    updateListQueries,
    FilterFields,
    ListTypeTitles,
    DraggableItemTypes,
    DEFAULT_BOARD_LIST_ITEMS_SIZE,
  } from 'ee_else_ce/boards/constants';
import {
    formatIssueInput,
    formatBoardLists,
    formatListIssues,
    formatListsPageInfo,
    formatIssue,
    updateListPosition,
    moveItemListHelper,
    getMoveData,
    FiltersInfo,
    filterVariables,
  } from 'ee_else_ce/boards/boards_util';
import { TYPE_ISSUE, WORKSPACE_GROUP, WORKSPACE_PROJECT } from '~/issues/constants';
import { defaultClient as gqlClient } from '~/graphql_shared/issuable_client';
import { fetchPolicies } from '~/lib/graphql';

import { fetchItemsForList } from './action_utils';

import * as types from './mutation_types';

export const fetchAssigneeSwimlanes = ({ state, commit, getters }, { fetchNext = false } = {}) => {
    const { boardLists } = state
    console.log(Object.keys(boardLists));
    return Promise.all(Object.keys(boardLists).filter(
        (listId) => fetchItemsForList({ state, commit, getters }, { listId, fetchNext, noEpicIssues: true })))
}

export const fetchIssuesForAssignee = ({ state, commit }, { id: assignee }) => {  
    // const { filterParams } = state;
    
    // const variables = {
    //     filters: { ...filterParams },
    // };
    
    // return fetchAndFormatListIssues(state, variables)
    //     .then(({ listItems }) => {
    //     commit(types.RECEIVE_ISSUES_FOR_EPIC_SUCCESS, { ...listItems });
    //     })
}
