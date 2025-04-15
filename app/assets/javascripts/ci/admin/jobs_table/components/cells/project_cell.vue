<script>
import LinkCell from '~/ci/runner/components/cells/link_cell.vue';

export default {
  components: {
    LinkCell,
  },
  props: {
    job: {
      type: Object,
      required: true,
    },
  },
  computed: {
    projectName() {
      return this.job.pipeline?.project?.fullPath || this.job.project?.name;
    },
    projectUrl() {
      return this.job.pipeline?.project?.webUrl || this.job.project?.webUrl;
    },
  },
};
</script>
<template>
  <div class="gl-truncate">
    <link-cell :href="projectUrl" data-testid="job-project-link">{{ projectName }}</link-cell>
  </div>
</template>
