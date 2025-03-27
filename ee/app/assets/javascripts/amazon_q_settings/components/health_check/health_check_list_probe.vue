<script>
import { GlIcon } from '@gitlab/ui';
import { HealthCheckStatus } from '../../lib/constants';

export default {
  name: 'HealthCheckListProbe',
  components: {
    GlIcon,
  },
  props: {
    probe: {
      type: Object,
      required: true,
    },
  },
  computed: {
    probeCSS() {
      switch (this.probe.status) {
        case HealthCheckStatus.FAILED:
          return 'gl-bg-red-50 gl-text-red-700';
        case HealthCheckStatus.ERROR:
          return 'gl-bg-orange-50 gl-text-orange-700';
        case HealthCheckStatus.INCOMPLETE:
          return 'gl-bg-neutral-50 gl-text-neutral-700';
        default:
          return 'gl-bg-green-50 gl-text-green-700';
      }
    },
    probeIcon() {
      switch (this.probe.status) {
        case HealthCheckStatus.FAILED:
          return { name: 'error', variant: 'danger' };
        case HealthCheckStatus.ERROR:
          return { name: 'warning', variant: 'warning' };
        case HealthCheckStatus.INCOMPLETE:
          return { name: 'dash-circle', variant: 'disabled' };
        default:
          return { name: 'check-circle', variant: 'success' };
      }
    },
  },
};
</script>

<template>
  <div
    class="gl-my-3 gl-rounded-small gl-px-3 gl-py-2"
    :class="probeCSS"
    data-testid="health-check-probe"
  >
    <gl-icon v-bind="probeIcon" />
    {{ probe.message }}
  </div>
</template>
