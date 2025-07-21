<script>
import { GlFilteredSearchSuggestion } from '@gitlab/ui';
import { pick } from 'lodash';
import { createAlert } from '~/alert';
import searchGroupsQuery from '~/boards/graphql/sub_groups.query.graphql';
import { __ } from '~/locale';
import filteredSearchTokenMixin from '~/vue_shared/mixins/filtered_search_token_mixin';
import BaseToken from '~/vue_shared/components/filtered_search_bar/tokens/base_token.vue';

export default {
  separator: '::',
  components: {
    BaseToken,
    GlFilteredSearchSuggestion,
  },
  mixins: [filteredSearchTokenMixin],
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
      groups: this.config.initialGroups || [],
      loading: false,
    };
  },
  computed: {
    defaultGroups() {
      return this.config.defaultGroups || [];
    },
  },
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
            this.groups = [parentGroup, ...(response?.descendantGroups?.nodes || [])];
          } else {
            this.groups = response.data.groups.nodes;
          }
        })
        .catch(() => createAlert({ message: __('There was a problem fetching groups.') }))
        .finally(() => {
          this.loading = false;
        });
    },
    getActiveGroup(groups, data) {
      if (data && groups.length) {
        return groups.find((group) => this.getValue(group) === data);
      }
      return undefined;
    },
    getValue(group) {
      return group.fullPath;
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
    :suggestions="groups"
    :get-active-token-value="getActiveGroup"
    :default-suggestions="defaultGroups"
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
        :value="getValue(group)"
      >
        {{ group.fullPath }}
      </gl-filtered-search-suggestion>
    </template>
  </base-token>
</template>
