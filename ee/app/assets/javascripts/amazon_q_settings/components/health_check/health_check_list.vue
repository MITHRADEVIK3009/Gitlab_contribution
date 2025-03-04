<script>
import {
  GlCard,
  GlButton,
  GlIcon,
  GlLoadingIcon,
  GlCollapse,
  GlExperimentBadge,
  GlTooltipDirective,
} from '@gitlab/ui';
import { __, s__ } from '~/locale';
import HealthCheckListLoader from '../../../usage_quotas/code_suggestions/components/health_check_list_loader.vue';
import HealthCheckListCategory from './health_check_list_category.vue';
import { probesByCategory, computeSuccessState } from './utils';
import { fetchHealthCheck } from './mock_api';
import { HealthCheckStatus } from './constants';

export default {
  name: 'HealthCheckList',
  components: {
    GlCard,
    GlButton,
    GlIcon,
    GlLoadingIcon,
    HealthCheckListLoader,
    GlCollapse,
    GlExperimentBadge,
    HealthCheckListCategory,
  },
  directives: {
    GlTooltip: GlTooltipDirective,
  },
  data() {
    return {
      healthStatus: null,
      probes: [],
      isLoading: true,
      expanded: false,
    };
  },
  computed: {
    healthCheckUI() {
      if (this.isLoading) {
        return {
          title: this.$options.i18n.updating,
          icon: 'status-health',
          variant: 'disabled',
        };
      }

      if (this.healthStatus === HealthCheckStatus.PASSED) {
        return {
          title: this.$options.i18n.noHealthProblems,
          icon: 'check-circle-filled',
          variant: 'success',
        };
      }

      if (this.healthStatus === HealthCheckStatus.ERROR) {
        return {
          title: this.$options.i18n.errorsWithSetup,
          icon: 'warning',
          variant: 'warning',
        };
      }

      return {
        title: this.$options.i18n.problemsWithSetup,
        icon: 'error',
        variant: 'danger',
      };
    },
    probesByCategory() {
      return probesByCategory(this.probes);
    },

    healthStatusText() {
      switch (this.healthStatus) {
        case HealthCheckStatus.PASSED:
          return this.$options.i18n.healthCheckSucceeded;
        case HealthCheckStatus.ERROR:
          return this.$options.i18n.healthCheckError;
        default:
          return this.$options.i18n.healthCheckFailed;
      }
    },
    expandIcon() {
      return this.expanded ? 'chevron-down' : 'chevron-right';
    },
    expandLabel() {
      return this.expanded ? this.$options.i18n.hideResults : this.$options.i18n.showResults;
    },
    expandText() {
      if (this.isLoading) {
        return this.$options.i18n.loadingTests;
      }

      return this.expanded ? this.$options.i18n.hideResults : this.healthStatusText;
    },
  },
  created() {
    this.runHealthCheck();
  },
  methods: {
    toggleExpanded() {
      this.expanded = !this.expanded;
    },
    onRunHealthCheckClick() {
      this.expanded = true;

      this.runHealthCheck();
    },
    async runHealthCheck() {
      this.probes = [];
      this.isLoading = true;
      try {
        const data = await fetchHealthCheck();
        const steps = data?.steps || [];
        this.probes = steps;
        this.healthStatus = computeSuccessState(steps);
      } catch (error) {
        this.healthStatus = false;
        this.probes = [];
      } finally {
        this.isLoading = false;
      }
    },

    downloadReport() {
      const cleanedProbes = this.probes.map(({ __typename, ...probe }) => probe);
      const reportData = JSON.stringify(cleanedProbes, null, 2);
      const blob = new Blob([reportData], { type: 'application/json' });
      const url = URL.createObjectURL(blob);
      const link = document.createElement('a');
      link.href = url;
      link.download = 'amazon_q_health_check_report.json';
      document.body.appendChild(link);
      link.click();
      document.body.removeChild(link);
      URL.revokeObjectURL(url);
    },
  },
  i18n: {
    healthCheckSucceeded: s__('AmazonQ|Amazon Q should be operational.'),
    healthCheckFailed: s__(
      'AmazonQ|Amazon Q is not operational. Resolve the issues and try again.',
    ),
    healthCheckError: s__(
      'AmazonQ|Amazon Q is not operational. Try running the health check again. ',
    ),
    loadingTests: s__('AmazonQ|Tests are running'),
    runHealthCheck: s__('AmazonQ|Run health check'),
    showResults: __('Show results'),
    hideResults: __('Hide results'),
    updating: s__('AmazonQ|Updating...'),
    noHealthProblems: s__('AmazonQ|No health problems detected'),
    problemsWithSetup: s__('AmazonQ|Problems detected with setup'),
    errorsWithSetup: s__('AmazonQ|Problems detected while running health check'),
    downloadReport: s__('AmazonQ|Download Report'),
  },
};
</script>
<template>
  <gl-card
    class="gl-mb-5"
    header-class="gl-flex gl-flex-col sm:gl-flex-row gl-items-center gl-gap-3 gl-px-5"
    body-class="gl-p-0"
  >
    <template #header>
      <gl-icon
        :name="healthCheckUI.icon"
        :variant="healthCheckUI.variant"
        data-testid="health-check-icon"
      />
      <h2
        class="gl-m-0 gl-items-center gl-text-lg gl-leading-24"
        :class="{ 'gl-text-subtle': isLoading }"
        data-testid="health-check-title"
      >
        {{ healthCheckUI.title }}
      </h2>

      <gl-button
        class="gl-ml-auto gl-w-full sm:-gl-my-2 sm:gl-w-auto"
        :loading="isLoading"
        :disabled="isLoading"
        data-testid="run-health-check-button"
        @click="onRunHealthCheckClick"
        >{{ $options.i18n.runHealthCheck }}</gl-button
      >

      <gl-button
        class="has-tooltip gl-w-full sm:gl-w-auto"
        :disabled="isLoading"
        category="secondary"
        icon="download"
        :aria-label="$options.i18n.downloadReport"
        :title="$options.i18n.downloadReport"
        data-testid="download-report-button"
        @click="downloadReport"
      />
    </template>

    <template #default>
      <div class="gl-flex gl-items-center gl-py-3 gl-pl-4 gl-pr-5">
        <gl-button
          :icon="expandIcon"
          :aria-label="expandLabel"
          size="small"
          class="gl-mr-3"
          data-testid="health-check-expand-button"
          @click="toggleExpanded"
        />
        <p class="gl-mb-0" data-testid="health-check-expand-text">{{ expandText }}</p>
        <gl-experiment-badge type="beta" class="gl-ml-auto gl-mr-0" />
      </div>
      <gl-collapse :visible="expanded" class="border-default gl-border-t">
        <div class="gl-p-5">
          <health-check-list-loader v-if="isLoading" />
          <div v-else class="gl-font-monospace" data-testid="health-check-results">
            <health-check-list-category
              v-for="category in probesByCategory"
              :key="category.title"
              :category="category"
            />
          </div>
        </div>
      </gl-collapse>
    </template>

    <template v-if="expanded" #footer>
      <gl-loading-icon v-if="isLoading" size="sm" class="gl-text-left" />
      <p v-else class="gl-mb-0" data-testid="health-check-footer-text">{{ healthStatusText }}</p>
    </template>
  </gl-card>
</template>
