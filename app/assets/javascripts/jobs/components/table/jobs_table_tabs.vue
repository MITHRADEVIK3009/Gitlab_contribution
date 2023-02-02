<script>
import { GlBadge, GlTab, GlTabs, GlLoadingIcon } from '@gitlab/ui';
import { s__ } from '~/locale';
import { limitedCounterWithDelimiter } from '~/lib/utils/text_utility';
import CancelJobs from '~/pages/admin/jobs/index/components/cancel_jobs.vue';
import { FINISHED_JOB_STATE, POSSIBLE_TABS } from './constants';

export default {
  components: {
    GlBadge,
    GlTab,
    GlTabs,
    GlLoadingIcon,
    CancelJobs,
  },
  inject: {
    jobStatuses: {
      default: {},
    },
    admin: {
      required: true,
    },
    url: {
      type: String,
      default: '',
    },
  },
  props: {
    allJobsCount: {
      type: Number,
      required: true,
    },
    pendingJobsCount: {
      type: Number,
      required: false,
      default: undefined,
    },
    runningJobsCount: {
      type: Number,
      required: false,
      default: undefined,
    },
    finishedJobsCount: {
      type: Number,
      required: false,
      default: undefined,
    },
    loading: {
      type: Boolean,
      required: true,
    },
    showStopAllJobsButton: {
      type: Boolean,
      required: false,
      default: false,
    },
    scope: {
      type: String,
      required: false,
      default: null,
    },
  },
  computed: {
    userTabs() {
      return [
        {
          text: s__('Jobs|All'),
          count: limitedCounterWithDelimiter(this.allJobsCount),
          scope: null,
          testId: 'jobs-all-tab',
          showBadge: true,
        },
        {
          text: s__('Jobs|Finished'),
          scope: [this.jobStatuses.success, this.jobStatuses.failed, this.jobStatuses.canceled],
          testId: 'jobs-finished-tab',
          showBadge: false,
        },
      ];
    },
    adminTabs() {
      return [
        {
          text: s__('Jobs|All'),
          count: limitedCounterWithDelimiter(this.allJobsCount),
          scope: null,
          testId: 'jobs-all-tab',
          active: this.getActive(null),
          showBadge: true,
        },
        {
          text: s__('Jobs|Pending'),
          count: limitedCounterWithDelimiter(this.pendingJobsCount),
          scope: [this.jobStatuses.pending],
          testId: 'jobs-pending-tab',
          active: this.getActive(this.jobStatuses.pending),
          showBadge: true,
        },
        {
          text: s__('Jobs|Running'),
          count: limitedCounterWithDelimiter(this.runningJobsCount),
          scope: [this.jobStatuses.running],
          testId: 'jobs-running-tab',
          active: this.getActive(this.jobStatuses.running),
          showBadge: true,
        },
        {
          text: s__('Jobs|Finished'),
          count: limitedCounterWithDelimiter(this.finishedJobsCount),
          scope: [this.jobStatuses.success, this.jobStatuses.failed, this.jobStatuses.canceled],
          testId: 'jobs-finished-tab',
          active: this.getActive([
            this.jobStatuses.success,
            this.jobStatuses.failed,
            this.jobStatuses.canceled,
          ]),
          showBadge: true,
        },
      ];
    },
    tabs() {
      return this.admin ? this.adminTabs : this.userTabs;
    },
    showLoadingIcon() {
      return this.loading && !this.allJobsCount;
    },
    selectedScope() {
      if (this.scope === 'finished') {
        return FINISHED_JOB_STATE;
      }

      if (this.scope !== null && POSSIBLE_TABS.includes(this.scope)) {
        return this.scope.toUpperCase();
      }

      return null;
    },
  },
  watch: {
    selectedScope: {
      immediate: true,
      handler(newScope) {
        if (newScope !== null) {
          this.clickTab(this.selectedScope);
        }
      },
    },
  },
  methods: {
    getActive(tabScope) {
      if (tabScope !== null && this.selectedScope !== null) {
        if (Array.isArray(tabScope) && Array.isArray(this.selectedScope)) {
          return JSON.stringify(FINISHED_JOB_STATE) === JSON.stringify(tabScope);
        }

        return this.selectedScope === tabScope;
      }

      return tabScope === null && this.selectedScope === null;
    },
    clickTab(scope) {
      this.$emit('fetchJobsByStatus', scope);
    },
  },
};
</script>

<template>
  <div class="gl-display-flex align-items-lg-center">
    <gl-tabs content-class="gl-py-0">
      <gl-tab
        v-for="tab in tabs"
        :key="tab.text"
        :active="tab.active"
        :title-link-attributes="/* eslint-disable @gitlab/vue-no-new-non-primitive-in-template */ {
          'data-testid': tab.testId,
        } /* eslint-enable @gitlab/vue-no-new-non-primitive-in-template */"
        @click="$emit('fetchJobsByStatus', tab.scope)"
      >
        <template #title>
          <span>{{ tab.text }}</span>
          <gl-loading-icon v-if="showLoadingIcon && tab.showBadge" class="gl-ml-2" />

          <gl-badge v-else-if="tab.showBadge" size="sm" class="gl-tab-counter-badge">
            {{ tab.count }}
          </gl-badge>
        </template>
      </gl-tab>
    </gl-tabs>
    <div class="gl-flex-grow-1"></div>
    <cancel-jobs v-if="showStopAllJobsButton" :url="url" />
  </div>
</template>
