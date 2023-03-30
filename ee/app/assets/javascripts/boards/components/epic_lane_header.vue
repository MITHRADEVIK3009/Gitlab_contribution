<script>
import { GlIcon, GlLink, GlLoadingIcon, GlPopover, GlTooltipDirective } from '@gitlab/ui';
import { mapGetters, mapState } from 'vuex';
import { formatDate } from '~/lib/utils/datetime_utility';
import { __, n__, sprintf } from '~/locale';
import timeagoMixin from '~/vue_shared/mixins/timeago';

export default {
  components: {
    GlIcon,
    GlLink,
    GlLoadingIcon,
    GlPopover,
  },
  directives: {
    GlTooltip: GlTooltipDirective,
  },
  mixins: [timeagoMixin],
  props: {
    epic: {
      type: Object,
      required: true,
    },
    lists: {
      type: Array,
      required: true,
    },
  },
  computed: {
    ...mapState(['groupingsFlags']),
    ...mapGetters(['getIssuesByEpic']),
    issuesCount() {
      return this.lists.reduce(
        (total, list) => total + this.getIssuesByEpic(list.id, this.epic.id).length,
        0,
      );
    },
    issuesCountTooltipText() {
      return n__(`%d issue in this group`, `%d issues in this group`, this.issuesCount);
    },
    epicTimeAgoString() {
      return this.isOpen
        ? sprintf(__(`Created %{epicTimeagoDate}`), {
            epicTimeagoDate: this.timeFormatted(this.epic.createdAt),
          })
        : sprintf(__(`Closed %{epicTimeagoDate}`), {
            epicTimeagoDate: this.timeFormatted(this.epic.closedAt),
          });
    },
    epicDateString() {
      return formatDate(this.epic.createdAt);
    },
    isLoading() {
      return Boolean(this.groupingsFlags[this.epic.id]?.isLoading);
    },
  },
};
</script>

<template>
  <span class="gl-py-3 gl-px-3 gl-display-flex gl-align-items-center">
    <h4
        ref="epicTitle"
        class="gl-my-0 gl-mr-3 gl-font-weight-bold gl-font-base gl-white-space-nowrap gl-text-overflow-ellipsis gl-overflow-hidden"
    >
        {{ epic.title }}
    </h4>
    <gl-popover :target="() => $refs.epicTitle" placement="top">
        <template #title>{{ epic.title }} &middot; {{ epic.reference }}</template>
        <div>{{ epicTimeAgoString }}</div>
        <div class="gl-mb-2">{{ epicDateString }}</div>
        <gl-link :href="epic.webUrl" class="gl-font-sm">{{ __('Go to epic') }}</gl-link>
    </gl-popover>
    <span
        v-if="!isLoading"
        v-gl-tooltip.hover
        :title="issuesCountTooltipText"
        class="gl-display-flex gl-align-items-center gl-text-gray-500"
        tabindex="0"
        :aria-label="issuesCountTooltipText"
        data-testid="epic-lane-issue-count"
    >
        <gl-icon class="gl-mr-2 gl-flex-shrink-0" name="issues" />
        <span aria-hidden="true">{{ issuesCount }}</span>
    </span>
    <gl-loading-icon v-else class="gl-p-2" />
  </span>        
</template>