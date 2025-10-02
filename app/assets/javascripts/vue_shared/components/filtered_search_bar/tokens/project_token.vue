<script>
import { GlFilteredSearchSuggestion } from '@gitlab/ui';
import glFilteredSearchTokenMixin from '~/vue_shared/mixins/filtered_search_token_mixin';
import BaseToken from '~/vue_shared/components/filtered_search_bar/tokens/base_token.vue';

import { createAlert } from '~/alert';
import { __ } from '~/locale';

// Used to add class unique fields to functions in mixin
/* eslint-disable no-unused-vars */
const defaultField = 'defaultProjects';
const initialField = 'initialProjects';
/* eslint-enable no-unused-vars */

export default {
  separator: '::',
  components: {
    BaseToken,
    GlFilteredSearchSuggestion,
  },
  mixins: [glFilteredSearchTokenMixin],
  methods: {
    fetchProjectsBySearchTerm(search = '') {
      this.loading = true;
      this.config
        .fetchProjects(search)
        .then(({ data }) => {
          this.entities = data.projects.nodes;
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
  },
};
</script>

<template>
  <base-token
    :config="config"
    :value="value"
    :active="active"
    :suggestions-loading="loading"
    :suggestions="entities"
    :default-suggestions="defaultEntities"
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
        :key="getValue(project, 'fullPath')"
        :value="getValue(project, 'fullPath')"
      >
        {{ project.fullPath }}
      </gl-filtered-search-suggestion>
    </template>
  </base-token>
</template>
