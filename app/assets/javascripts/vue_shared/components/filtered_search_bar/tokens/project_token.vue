<script>
import { GlFilteredSearchSuggestion } from '@gitlab/ui';
import projectsAutocompleteQuery from '~/graphql_shared/queries/projects_autocomplete.query.graphql';
import glFilteredSearchTokenMixin from '~/vue_shared/mixins/filtered_search_token_mixin';
import BaseToken from '~/vue_shared/components/filtered_search_bar/tokens/base_token.vue';

import { createAlert } from '~/alert';
import { __ } from '~/locale';

export default {
  separator: '::',
  components: {
    BaseToken,
    GlFilteredSearchSuggestion,
  },
  mixins: [glFilteredSearchTokenMixin],
  props: {
    config: {
      type: Object,
      required: true,
    },
    value: {
      type: Object,
      required: true,
    },
    active: {
      type: Boolean,
      required: true,
    },
  },
  data() {
    return {
      projects: this.config.initialProjects || [],
      loading: false,
    };
  },
  computed: {
    defaultProjects() {
      return this.config.defaultProjects || [];
    },
  },
  methods: {
    fetchProjectsBySearchTerm(search = '') {
      this.loading = true;
      return this.$apollo
        .query({
          query: projectsAutocompleteQuery,
          variables: { search },
        })
        .then(({ data }) => {
          this.projects = data.projects.nodes;
        })
        .catch(() =>
          createAlert({
            message: __('There was a problem fetching projects.'),
          }),
        )
        .finally(() => {
          this.loading = false;
        });
    },
    getValue(project) {
      return project.fullPath;
    },
  },
};
</script>

<template>
  <base-token
    :config="config"
    :value="value"
    :active="active"
    :suggestions-loading="loading"
    :suggestions="projects"
    :default-suggestions="defaultProjects"
    search-by="title"
    :value-identifier="getValue"
    v-bind="$attrs"
    @fetch-suggestions="fetchProjectsBySearchTerm"
    v-on="$listeners"
  >
    <template #view="{ viewTokenProps: { inputValue, activeTokenValue } }">
      {{ activeTokenValue ? displayValue(activeTokenValue, 'fullPath') : inputValue }}
    </template>
    <template #suggestions-list="{ suggestions }">
      <gl-filtered-search-suggestion
        v-for="project in suggestions"
        :key="getValue(project)"
        :value="getValue(project)"
      >
        {{ project.fullPath }}
      </gl-filtered-search-suggestion>
    </template>
  </base-token>
</template>
