<script>
import { GlButton, GlTooltipDirective } from '@gitlab/ui';
import { mapActions, mapGetters, mapState } from 'vuex';
import { __ } from '~/locale';
import timeagoMixin from '~/vue_shared/mixins/timeago';
import { formatListIssuesForLanes } from 'ee/boards/boards_util';
import listsIssuesQuery from '~/boards/graphql/lists_issues.query.graphql';
import { 
  BoardType,
  GroupByParamType,
} from 'ee_else_ce/boards/constants';
import IssuesLaneList from './issues_lane_list.vue';
import EpicLaneHeader from './epic_lane_header.vue';

export default {
  components: {
    EpicLaneHeader,
    GlButton,
    IssuesLaneList,
  },
  directives: {
    GlTooltip: GlTooltipDirective,
  },
  mixins: [timeagoMixin],
  inject: ['fullPath', 'boardType', 'isApolloBoard'],
  props: {
    grouping: {
      type: Object,
      required: true,
    },
    lists: {
      type: Array,
      required: true,
    },
    canAdminList: {
      type: Boolean,
      required: false,
      default: false,
    },
    boardId: {
      type: String,
      required: true,
    },
    filterParams: {
      type: Object,
      required: true,
    },
    swimlanesSelection: {
      type: String,
      required: true,
    },
  },
  data() {
    const { userPreferences } = this.grouping;

    const { collapsed = false } = userPreferences || {};

    return {
      isCollapsed: collapsed,
      listsWithIssues: [],
    };
  },
  apollo: {
    listsWithIssues: {
      query: listsIssuesQuery,
      variables() {
        return {
          fullPath: this.fullPath,
          boardId: this.boardId,
          filters: { ...this.filterParams, epicId: this.grouping.id }, // TODO
          isGroup: this.boardType === BoardType.group,
          isProject: this.boardType === BoardType.project,
        };
      },
      context: {
        isSingleRequest: true,
      },
      skip() {
        return !this.isApolloBoard;
      },
      update(data) {
        return data[this.boardType]?.board.lists.nodes;
      },
    },
  },
  computed: {
    ...mapState(['groupingsFlags']),
    ...mapGetters(['getIssuesByEpic']), // TODO
    chevronTooltip() {
      return this.isCollapsed ? __('Expand') : __('Collapse');
    },
    chevronIcon() {
      return this.isCollapsed ? 'chevron-right' : 'chevron-down';
    },
    issuesCount() {
      if (this.isApolloBoard) {
        return this.listsWithIssues.reduce((total, list) => total + list.issues.nodes.length, 0);
      }
      return this.lists.reduce(
        (total, list) => total + this.getIssuesByEpic(list.id, this.grouping.id).length, // TODO
        0,
      );
    },
    isLoading() {
      return Boolean(this.groupingsFlags[this.grouping.id]?.isLoading);
    },
    shouldDisplay() {
      return this.issuesCount > 0 || this.isLoading;
    },
    showUnassignedLane() {
      return !this.isCollapsed && this.issuesCount > 0;
    },
    issuesByList() {
      return formatListIssuesForLanes(this.listsWithIssues);
    },
    isEpicSwimlaneSelected() {
      return this.swimlanesSelection === GroupByParamType.epic;
    }
  },
  watch: {
    'filterParams.epicId': { // TODO
      handler(epicId) {
        if (!epicId || epicId === this.group.id) {
          this.fetchIssuesForGroup(GroupByParamType.epic, this.grouping.id);
        }
      },
      deep: true,
    },
  },
  mounted() { 
    this.fetchIssuesForGroup(GroupByParamType.epic, this.grouping.id); // TODO
  },
  methods: {
    ...mapActions(['updateBoardEpicUserPreferences', 'setError', 'fetchIssuesForGroup']),
    toggleCollapsed() {
      this.isCollapsed = !this.isCollapsed;

      this.updateBoardEpicUserPreferences({ // TODO
        collapsed: this.isCollapsed,
        epicId: this.grouping.id, // TODO
      }).catch(() => {
        this.setError({ message: __('Unable to save your preference'), captureError: true });
      });
    },
    getIssuesByList(listId) {
      if (this.isApolloBoard) {
        return this.issuesByList[listId];
      }
      return this.getIssuesByEpic(listId, this.grouping.id);
    },
  },
};
</script>

<template>
  <div v-if="shouldDisplay" class="board-epic-lane-container">
    <div class="gl-py-3 gl-px-3 gl-display-flex gl-align-items-center">
      <gl-button
          v-gl-tooltip.hover.right
          :aria-label="chevronTooltip"
          :title="chevronTooltip"
          :icon="chevronIcon"
          class="gl-mr-2 gl-cursor-pointer"
          category="tertiary"
          size="small"
          @click="toggleCollapsed"
      />
      <epic-lane-header
        v-if="isEpicSwimlaneSelected"
        :epic="grouping"
        :lists="lists"
      />
    </div>
    <div
      v-if="showUnassignedLane"
      class="gl-display-flex gl-pb-5 board-epic-lane-issues"
      data-testid="board-epic-lane-issues"
    >
      <issues-lane-list
        v-for="list in lists"
        :key="`${list.id}-issues`"
        :list="list"
        :issues="getIssuesByList(list.id)"
        :epic-id="grouping.id"
        :epic-is-confidential="grouping.confidential"
        :can-admin-list="canAdminList"
      />
    </div>
  </div>
</template>
