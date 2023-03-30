import createStateCE from '~/boards/stores/state';

export default () => ({
  ...createStateCE(),

  allowSubEpics: false,
  canAdminEpic: false,
  isShowingGroupingSwimlanes: false,
  groupsSwimlanesFetchInProgress: {
    groupLanesFetchInProgress: false,
    listItemsFetchInProgress: false,
    groupLanesFetchMoreInProgress: false,
  },
  hasMoreGroups: false,
  groupsEndCursor: null,
  groups: [],
  groupingsFlags: {},
  assignees: [],
  assigneesLoading: false,
  selectedGroup: {},
  subGroups: [],
  subGroupsFlags: {
    isLoading: false,
    isLoadingMore: false,
    pageInfo: {},
  },
  fullBoardIssuesCount: {},
});
