<script>
import { mapGetters } from 'vuex';
import { refreshCurrentPage, queryToObject } from '~/lib/utils/url_utility';
import BoardContent from '~/boards/components/board_content.vue';
import BoardSettingsSidebar from '~/boards/components/board_settings_sidebar.vue';
import BoardTopBar from '~/boards/components/board_top_bar.vue';
import { GroupByParamType } from 'ee_else_ce/boards/constants';

export default {
  components: {
    BoardContent,
    BoardSettingsSidebar,
    BoardTopBar,
  },
  inject: ['initialBoardId', 'initialFilterParams'],
  data() {
    return {
      boardId: this.initialBoardId,
      filterParams: { ...this.initialFilterParams },
      swimlanesSelection: queryToObject(window.location.search).group_by ?? GroupByParamType.none,
    };
  },
  computed: {
    ...mapGetters(['isSidebarOpen']),
    swimlanesSelectionAggregate() {
      return (gon?.licensed_features?.swimlanes) ? this.swimlanesSelection : GroupByParamType.none;
    },
  },
  created() {
    window.addEventListener('popstate', refreshCurrentPage);
  },
  destroyed() {
    window.removeEventListener('popstate', refreshCurrentPage);
  },
  methods: {
    switchBoard(id) {
      this.boardId = id;
    },
    setFilters(filters) {
      const filterParams = { ...filters };
      if (filterParams.groupBy) delete filterParams.groupBy;
      this.filterParams = filterParams;
    },
  },
};
</script>

<template>
  <div class="boards-app gl-relative" :class="{ 'is-compact': isSidebarOpen }">
    <board-top-bar
      :board-id="boardId"
      :swimlanes-selection="swimlanesSelectionAggregate"
      @switchBoard="switchBoard"
      @setFilters="setFilters"
      @toggleSwimlanes="swimlanesSelection = $event"
    />
    <board-content
      :board-id="boardId"
      :swimlanes-selection="swimlanesSelectionAggregate"
      :filter-params="filterParams"
    />
    <board-settings-sidebar />
  </div>
</template>
