<script>
import { GlFilteredSearchSuggestion } from '@gitlab/ui';
import { pick } from 'lodash';
import { createAlert } from '~/alert';
import searchGroupsQuery from '~/boards/graphql/sub_groups.query.graphql';
import { __ } from '~/locale';
import filteredSearchTokenMixin from '~/vue_shared/mixins/filtered_search_token_mixin';
import BaseToken from '~/vue_shared/components/filtered_search_bar/tokens/base_token.vue';

// Used to add class unique fields to functions in mixin
/* eslint-disable no-unused-vars */
const defaultField = 'defaultGroups';
const initialField = 'initialGroups';
/* eslint-enable no-unused-vars */

export default {
  separator: '::',
  components: {
    BaseToken,
    GlFilteredSearchSuggestion,
  },
  mixins: [filteredSearchTokenMixin],

  methods: {
    fetchGroups(search = '') {
      return this.$apollo
        .query({
          query: searchGroupsQuery,
          variables: { fullPath: this.config.fullPath, search },
        })
        .then(({ data }) => data.group);
    },
    fetchGroupsBySearchTerm(search) {
      this.loading = true;
      const fetchPromise = Object.hasOwn(this.config, 'fetchGroups')
        ? this.config.fetchGroups(search)
        : this.fetchGroups(search);

      fetchPromise
        .then((response) => {
          if (Object.hasOwn(response, 'descendantGroups')) {
            const parentGroup = pick(response, ['id', 'name', 'fullName', 'fullPath']) || {};
            this.entities = [parentGroup, ...(response?.descendantGroups?.nodes || [])];
          } else {
            this.entities = response.data.groups.nodes;
          }
        })
        .catch(() => createAlert({ message: __('There was a problem fetching groups.') }))
        .finally(() => {
          this.loading = false;
        });
    },
    getActiveGroup(entities, data) {
      if (data && entities.length) {
        return entities.find((group) => this.getValue(group) === data);
      }
      return undefined;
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
    :get-active-token-value="getActiveGroup"
    :default-suggestions="defaultEntities"
    search-by="title"
    :value-identifier="getValue"
    v-bind="$attrs"
    @fetch-suggestions="fetchGroupsBySearchTerm"
    v-on="$listeners"
  >
    <template #view="{ viewTokenProps: { inputValue, activeTokenValue } }">
      {{ activeTokenValue ? displayValue(activeTokenValue, 'fullPath') : inputValue }}
    </template>
    <template #suggestions-list="{ suggestions }">
      <gl-filtered-search-suggestion
        v-for="group in suggestions"
        :key="displayValue(group, 'fullPath')"
        :value="getValue(group, 'fullPath')"
      >
        {{ group.fullPath }}
      </gl-filtered-search-suggestion>
    </template>
  </base-token>
</template>
