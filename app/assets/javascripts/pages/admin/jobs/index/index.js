import Vue from 'vue';
import VueApollo from 'vue-apollo';
import Translate from '~/vue_shared/translate';
import cacheConfig from '~/jobs/components/table/graphql/cache_config';
import JobsTableApp from '~/jobs/components/table/jobs_table_app.vue';
import createDefaultClient from '~/lib/graphql';

Vue.use(Translate);
Vue.use(VueApollo);

const client = createDefaultClient({}, { cacheConfig });

const apolloProvider = new VueApollo({
  defaultClient: client,
});

export function initAdminJobsTable() {
  const containerEl = document.getElementById('js-jobs-table');

  if (!containerEl) return false;

  const { jobStatuses, emptyStateSvgPath, url, scope } = containerEl.dataset;

  return new Vue({
    el: containerEl,
    apolloProvider,
    provide: {
      emptyStateSvgPath,
      jobStatuses: JSON.parse(jobStatuses),
      admin: true,
      url,
      jobScope: scope,
    },
    render(createElement) {
      return createElement(JobsTableApp);
    },
  });
}

initAdminJobsTable();
