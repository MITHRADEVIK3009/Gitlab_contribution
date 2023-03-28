<script>
import { mapActions } from 'vuex';
import { GlDropdown, GlDropdownItem } from '@gitlab/ui';
import { __ } from '~/locale';
import Tracking from '~/tracking';
import { historyPushState } from '~/lib/utils/common_utils';
import { mergeUrlParams, removeParams } from '~/lib/utils/url_utility';
import { GroupByParamType } from 'ee_else_ce/boards/constants';

const trackingMixin = Tracking.mixin();

export default {
  components: {
    GlDropdown,
    GlDropdownItem,
  },
  mixins: [trackingMixin],
  inject: ['isApolloBoard'],
  props: {
    swimlanesSelection: {
      type: String,
      required: true,
    },
  },
  computed: {
    groupByEpicLabel() {
      return __('Epic');
    },
    groupByAssigneeLabel() {
      return __('Assignee');
    },
    groupByNoneLabel() {
      return __('No grouping');
    },
    dropdownLabel() {
      if(this.isSwimlaneSelected(this.epicParam)) {
        return this.groupByEpicLabel;
      }
      if(this.isSwimlaneSelected(this.assigneeParam)) {
        return this.groupByAssigneeLabel;
      }
      return __('None');
    },
    noneParam() {
      return GroupByParamType.none;
    },
    epicParam() {
      return GroupByParamType.epic;
    },
    assigneeParam() {
      return GroupByParamType.assignee;
    },
  },
  methods: {
    ...mapActions(['fetchEpicsSwimlanes', 'fetchAssigneeSwimlanes', 'fetchLists']),
    toggleSwimlanes(selection) {
      switch(selection) {
        case GroupByParamType.epic:
          historyPushState(
            mergeUrlParams({ group_by: GroupByParamType.epic }, window.location.href, {
              spreadArrays: true,
            }),
          );
          this.$emit('toggleSwimlanes', GroupByParamType.epic);
          if (!this.isApolloBoard) {
            this.fetchEpicsSwimlanes();
            this.fetchLists();
          }
          break;
        case GroupByParamType.assignee:
          historyPushState(
            mergeUrlParams({ group_by: GroupByParamType.assignee }, window.location.href, {
              spreadArrays: true,
            }),
          );
          this.$emit('toggleSwimlanes', GroupByParamType.assignee);
          if (!this.isApolloBoard) {
            this.fetchEpicsSwimlanes();
            this.fetchLists();
          }
          break;
        default:
          historyPushState(removeParams(['group_by']), window.location.href, true);
          this.$emit('toggleSwimlanes', GroupByParamType.none);
          break;
      }

    },
    onToggle(selection) {
      // Track toggle event
      this.track('click_toggle_swimlanes_button', {
        label: 'toggle_swimlanes',
        property: this.isSwimlanesOn ? 'off' : 'on',
      });
      // Track if the board has swimlane active
      if (!this.isSwimlaneSelected(this.noneParam)) {
        this.track('click_toggle_swimlanes_button', {
          label: 'swimlanes_active',
        });
      }
      this.toggleSwimlanes(selection);
    },
    isSwimlaneSelected(selection) {
      return this.swimlanesSelection === selection;
    }
  },
};
</script>

<template>
  <div
    class="board-swimlanes-toggle-wrapper gl-md-display-flex gl-align-items-center gl-ml-3"
    data-testid="toggle-swimlanes"
  >
    <span
      class="board-swimlanes-toggle-text gl-white-space-nowrap gl-font-weight-bold gl-line-height-normal"
      data-testid="toggle-swimlanes-label"
    >
      {{ __('Group by') }}
    </span>
    <gl-dropdown right :text="dropdownLabel" class="gl-ml-3" toggle-class="gl-line-height-normal!">
      <gl-dropdown-item is-check-item :is-checked="isSwimlaneSelected(noneParam)" @click="onToggle(noneParam)">{{
        groupByNoneLabel
      }}</gl-dropdown-item>
      <gl-dropdown-item is-check-item :is-checked="isSwimlaneSelected(assigneeParam)" @click="onToggle(assigneeParam)">{{
        groupByAssigneeLabel
      }}</gl-dropdown-item>
      <gl-dropdown-item is-check-item :is-checked="isSwimlaneSelected(epicParam)" @click="onToggle(epicParam)">{{
        groupByEpicLabel
      }}</gl-dropdown-item>
    </gl-dropdown>
  </div>
</template>
