<script>
import { createAlert } from '~/alert';
import CrudComponent from '~/vue_shared/components/crud_component.vue';
import JobsTable from '~/ci/jobs_page/components/jobs_table.vue';
import runnerJobsQuery from '../graphql/show/runner_jobs.query.graphql';
import {
  I18N_FETCH_ERROR,
  I18N_JOBS,
  I18N_NO_JOBS_FOUND,
  RUNNER_DETAILS_JOBS_PAGE_SIZE,
  DEFAULT_FIELDS_RUNNER_JOBS,
} from '../constants';
import { captureException } from '../sentry_utils';
import { getPaginationVariables } from '../utils';
import RunnerPagination from './runner_pagination.vue';
import RunnerJobsEmptyState from './runner_jobs_empty_state.vue';

export default {
  name: 'RunnerJobs',
  components: {
    CrudComponent,
    JobsTable,
    RunnerPagination,
    RunnerJobsEmptyState,
  },
  props: {
    runner: {
      type: Object,
      required: true,
    },
  },
  data() {
    return {
      jobs: {
        items: [],
        pageInfo: {},
      },
      DEFAULT_FIELDS_RUNNER_JOBS,
      pagination: {},
    };
  },
  apollo: {
    jobs: {
      query: runnerJobsQuery,
      variables() {
        return this.variables;
      },
      update({ runner }) {
        return {
          items: runner?.jobs?.nodes || [],
          pageInfo: runner?.jobs?.pageInfo || {},
        };
      },
      error(error) {
        createAlert({ message: I18N_FETCH_ERROR });
        captureException({ error, component: this.$options.name });
      },
    },
  },
  computed: {
    variables() {
      const { id } = this.runner;
      return {
        id,
        ...getPaginationVariables(this.pagination, RUNNER_DETAILS_JOBS_PAGE_SIZE),
      };
    },
    loading() {
      return this.$apollo.queries.jobs.loading;
    },
  },
  methods: {
    onPaginationInput(value) {
      this.pagination = value;
    },
  },
  I18N_JOBS,
  I18N_NO_JOBS_FOUND,
};
</script>

<template>
  <crud-component
    :title="$options.I18N_JOBS"
    icon="pipeline"
    :count="runner.jobCount"
    :is-loading="loading"
    class="gl-mt-5"
  >
    <jobs-table
      v-if="jobs.items.length"
      :jobs="jobs.items"
      :table-fields="DEFAULT_FIELDS_RUNNER_JOBS"
      admin
      class="gl-table-no-top-border"
    />

    <runner-jobs-empty-state v-else />

    <template #pagination>
      <runner-pagination
        :disabled="loading"
        :page-info="jobs.pageInfo"
        @input="onPaginationInput"
      />
    </template>
  </crud-component>
</template>
