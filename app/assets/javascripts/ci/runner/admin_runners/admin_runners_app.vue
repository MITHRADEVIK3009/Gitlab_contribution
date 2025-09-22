<script>
import { GlButton, GlLink } from '@gitlab/ui';
import { createAlert } from '~/alert';
import { updateHistory } from '~/lib/utils/url_utility';
import { fetchPolicies } from '~/lib/graphql';
import { upgradeStatusTokenConfig } from 'ee_else_ce/ci/runner/components/search_tokens/upgrade_status_token_config';
import {
  fromUrlQueryToSearch,
  fromSearchToUrl,
  fromSearchToVariables,
  isSearchFiltered,
} from 'ee_else_ce/ci/runner/runner_search_utils';
import glFeatureFlagsMixin from '~/vue_shared/mixins/gl_feature_flags_mixin';

import allRunnersQuery from 'ee_else_ce/ci/runner/graphql/list/all_runners.query.graphql';
import allRunnersCountQuery from 'ee_else_ce/ci/runner/graphql/list/all_runners_count.query.graphql';
import usersSearchAllQuery from '~/graphql_shared/queries/users_search_all.query.graphql';
import groupsAutocompleteQuery from '~/graphql_shared/queries/groups_autocomplete.query.graphql';
import projectsAutocompleteQuery from '~/graphql_shared/queries/projects_autocomplete.query.graphql';

import RunnerListHeader from '../components/runner_list_header.vue';
import RegistrationDropdown from '../components/registration/registration_dropdown.vue';
import RunnerFilteredSearchBar from '../components/runner_filtered_search_bar.vue';
import RunnerList from '../components/runner_list.vue';
import RunnerListEmptyState from '../components/runner_list_empty_state.vue';
import RunnerName from '../components/runner_name.vue';
import RunnerStats from '../components/stat/runner_stats.vue';
import RunnerPagination from '../components/runner_pagination.vue';
import RunnerTypeTabs from '../components/runner_type_tabs.vue';
import RunnerActionsCell from '../components/cells/runner_actions_cell.vue';

import { pausedTokenConfig } from '../components/search_tokens/paused_token_config';
import { statusTokenConfig } from '../components/search_tokens/status_token_config';
import { tagTokenConfig } from '../components/search_tokens/tag_token_config';
import { versionTokenConfig } from '../components/search_tokens/version_token_config';
import { creatorTokenConfig } from '../components/search_tokens/creator_token_config';
import { groupTokenConfig } from '../components/search_tokens/group_token_config';
import { projectTokenConfig } from '../components/search_tokens/project_token_config';
import {
  ADMIN_FILTERED_SEARCH_NAMESPACE,
  INSTANCE_TYPE,
  I18N_FETCH_ERROR,
  FILTER_CSS_CLASSES,
  PARAM_KEY_PROJECT,
  PARAM_KEY_GROUP,
} from '../constants';
import { captureException } from '../sentry_utils';

export default {
  name: 'AdminRunnersApp',
  components: {
    GlButton,
    GlLink,
    RunnerListHeader,
    RegistrationDropdown,
    RunnerFilteredSearchBar,
    RunnerList,
    RunnerListEmptyState,
    RunnerName,
    RunnerStats,
    RunnerPagination,
    RunnerTypeTabs,
    RunnerActionsCell,
    RunnerDashboardLink: () =>
      import('ee_component/ci/runner/components/runner_dashboard_link.vue'),
  },
  mixins: [glFeatureFlagsMixin()],
  props: {
    newRunnerPath: {
      type: String,
      required: true,
    },
    allowRegistrationToken: {
      type: Boolean,
      required: false,
      default: false,
    },
    registrationToken: {
      type: String,
      required: false,
      default: null,
    },
    canAdminRunners: {
      type: Boolean,
      required: true,
    },
  },
  data() {
    return {
      search: fromUrlQueryToSearch(),
      projectTokenPreselected: false,
      groupTokenPreselected: false,
      runners: {
        items: [],
        pageInfo: {},
      },
    };
  },
  apollo: {
    runners: {
      query: allRunnersQuery,
      // Runners can be updated by users directly in this list.
      // A "cache and network" policy prevents outdated filtered
      // results.
      fetchPolicy: fetchPolicies.CACHE_AND_NETWORK,
      variables() {
        return this.variables;
      },
      update(data) {
        const { runners } = data;
        return {
          items: runners?.nodes || [],
          pageInfo: runners?.pageInfo || {},
        };
      },
      error(error) {
        createAlert({ message: I18N_FETCH_ERROR });

        this.reportToSentry(error);
      },
    },
  },
  computed: {
    variables() {
      return fromSearchToVariables(this.search);
    },
    countVariables() {
      // Exclude pagination variables, leave only filters variables
      const { sort, before, last, after, first, ...countVariables } = this.variables;
      return countVariables;
    },
    runnersLoading() {
      return this.$apollo.queries.runners.loading;
    },
    noRunnersFound() {
      return !this.runnersLoading && !this.runners.items.length;
    },
    isTokenEnabled() {
      return Boolean(this.glFeatures.filterRunnersByProjectAndGroup);
    },
    isProjectTokenVisible() {
      return (
        this.projectTokenPreselected ||
        Boolean(this.search.filters.find((f) => f.type === PARAM_KEY_PROJECT)) ||
        !this.isTokenEnabled
      );
    },

    isGroupTokenVisible() {
      return (
        this.groupTokenPreselected ||
        Boolean(this.search.filters.find((f) => f.type === PARAM_KEY_GROUP)) ||
        !this.isTokenEnabled
      );
    },

    searchTokens() {
      const preloadedUsers = [];
      if (gon.current_user_id) {
        preloadedUsers.push({
          id: gon.current_user_id,
          name: gon.current_user_fullname,
          username: gon.current_username,
          avatar_url: gon.current_user_avatar_url,
        });
      }

      const tokens = [
        {
          ...creatorTokenConfig,
          fetchUsers: (search) => {
            return this.$apollo
              .query({
                query: usersSearchAllQuery,
                variables: { search },
              })
              .then(({ data }) => data.users.nodes);
          },
          defaultUsers: [],
          preloadedUsers,
        },
        {
          ...groupTokenConfig,
          fetchGroups: (search = '') => {
            return this.$apollo.query({
              query: groupsAutocompleteQuery,
              variables: { search },
            });
          },
          defaultGroups: [],
          preloadedGroups: [],
          skipIdPrefix: true,
          disabled: this.isProjectTokenVisible,
        },
        pausedTokenConfig,
        {
          ...projectTokenConfig,
          fetchProjects: (search = '') => {
            return this.$apollo.query({
              query: projectsAutocompleteQuery,
              variables: { search },
            });
          },
          disabled: this.isGroupTokenVisible,
        },
        statusTokenConfig,
        {
          ...tagTokenConfig,
          recentSuggestionsStorageKey: `${this.$options.filteredSearchNamespace}-recent-tags`,
        },
        versionTokenConfig,
        upgradeStatusTokenConfig,
      ];
      return tokens;
    },
    isSearchFiltered() {
      return isSearchFiltered(this.search);
    },
  },
  watch: {
    search: {
      deep: true,
      handler() {
        // TODO Implement back button response using onpopstate
        // See: https://gitlab.com/gitlab-org/gitlab/-/issues/333804
        updateHistory({
          url: fromSearchToUrl(this.search),
          title: document.title,
        });
      },
    },
  },
  methods: {
    onUpdated(event) {
      // When a runner becomes paused or is deleted, the tab count can
      // become stale, refetch outdated counts.
      this.refetchCounts();

      if (event?.message) {
        this.$root.$toast?.show(event.message);
      }
    },
    refetchCounts() {
      this.$apollo.getClient().refetchQueries({ include: [allRunnersCountQuery] });
    },
    reportToSentry(error) {
      captureException({ error, component: this.$options.name });
    },
    onInput(value) {
      this.search = value;
      this.projectTokenPreselected = false;
      this.groupTokenPreselected = false;
    },
    onPaginationInput(value) {
      this.search.pagination = value;
    },
    onTokenComplete(token) {
      if (token.type === PARAM_KEY_PROJECT) {
        this.projectTokenPreselected = true;
      } else if (token.type === PARAM_KEY_GROUP) {
        this.groupTokenPreselected = true;
      }
    },
    onTokenDestroy(token) {
      if (token.type === PARAM_KEY_PROJECT) {
        this.projectTokenPreselected = false;
      } else if (token.type === PARAM_KEY_GROUP) {
        this.groupTokenPreselected = false;
      }
    },
  },
  filteredSearchNamespace: ADMIN_FILTERED_SEARCH_NAMESPACE,
  INSTANCE_TYPE,
  FILTER_CSS_CLASSES,
};
</script>
<template>
  <div>
    <runner-list-header>
      <template #title>{{ s__('Runners|Runners') }}</template>
      <template #actions>
        <runner-dashboard-link />
        <gl-button v-if="canAdminRunners" :href="newRunnerPath" variant="confirm">
          {{ s__('Runners|Create instance runner') }}
        </gl-button>
        <registration-dropdown
          v-if="canAdminRunners"
          :allow-registration-token="allowRegistrationToken"
          :registration-token="registrationToken"
          :type="$options.INSTANCE_TYPE"
        />
      </template>
    </runner-list-header>

    <runner-type-tabs
      v-model="search"
      :count-scope="$options.INSTANCE_TYPE"
      :count-variables="countVariables"
    />

    <runner-filtered-search-bar
      :value="search"
      :class="$options.FILTER_CSS_CLASSES"
      :tokens="searchTokens"
      :namespace="$options.filteredSearchNamespace"
      @token-complete="onTokenComplete"
      @token-destroy="onTokenDestroy"
      @input="onInput"
    />

    <runner-stats :scope="$options.INSTANCE_TYPE" :variables="countVariables" />

    <runner-list-empty-state
      v-if="noRunnersFound"
      :registration-token="registrationToken"
      :is-search-filtered="isSearchFiltered"
      :new-runner-path="newRunnerPath"
    />
    <template v-else>
      <runner-list
        :runners="runners.items"
        :loading="runnersLoading"
        :checkable="canAdminRunners"
        @toggledPaused="onUpdated"
        @deleted="onUpdated"
      >
        <template #runner-name="{ runner }">
          <gl-link :href="runner.adminUrl">
            <runner-name :runner="runner" />
          </gl-link>
        </template>
        <template #runner-actions-cell="{ runner }">
          <runner-actions-cell
            :runner="runner"
            :edit-url="runner.editAdminUrl"
            @toggledPaused="onUpdated"
            @deleted="onUpdated"
          />
        </template>
      </runner-list>
    </template>

    <runner-pagination
      class="gl-mt-3"
      :disabled="runnersLoading"
      :page-info="runners.pageInfo"
      @input="onPaginationInput"
    />
  </div>
</template>
