<script>
import { GlFilteredSearchSuggestion } from '@gitlab/ui';
import { createAlert } from '~/alert';
import { __ } from '~/locale';
import BaseToken from '~/vue_shared/components/filtered_search_bar/tokens/base_token.vue';
import { stripQuotes } from '~/lib/utils/text_utility';
import getJobArtifactRefnameQuery from './get_job_artifact_refname.query.graphql';

export default {
  components: {
    BaseToken,
    GlFilteredSearchSuggestion,
  },
  inject: {
    projectPath: {
      type: String,
      required: true,
    },
  },

  props: {
    active: {
      type: Boolean,
      required: true,
    },
    config: {
      type: Object,
      required: true,
    },
    value: {
      type: Object,
      required: true,
    },
  },
  data() {
    return {
      refs: [],
      loading: false,
    };
  },
  computed: {
    sortedUniqueRefs() {
      return [...new Set(this.refs)].sort();
    },
    emptySuggestions() {
      return [];
    },
  },

  methods: {
    getRefValue(ref) {
      return ref;
    },
    getActiveRef(refs, data) {
      return refs.find((ref) => this.getRefValue(ref) === stripQuotes(data));
    },
    fetchRefs(searchTerm = '') {
      this.loading = true;

      this.$apollo
        .query({
          query: getJobArtifactRefnameQuery,
          variables: {
            projectPath: this.projectPath,
            refName: searchTerm,
          },
        })
        .then(({ data }) => {
          const nodes = data.project?.jobs?.nodes || [];

          this.refs = nodes.map((node) => node.refName).filter(Boolean);
        })
        .catch(() => {
          createAlert({ message: __('There was a problem fetching ref names.') });
        })
        .finally(() => {
          this.loading = false;
        });
    },
  },
};
</script>

<template>
  <base-token
    :active="active"
    :config="config"
    :value="value"
    :default-suggestions="emptySuggestions"
    :suggestions="sortedUniqueRefs"
    :suggestions-loading="loading"
    :get-active-token-value="getActiveRef"
    :value-identifier="getRefValue"
    v-bind="$attrs"
    @fetch-suggestions="fetchRefs"
    v-on="$listeners"
  >
    <template #view="{ viewTokenProps: { inputValue, activeTokenValue } }">
      {{ activeTokenValue || inputValue }}
    </template>

    <template #suggestions-list="{ suggestions }">
      <gl-filtered-search-suggestion
        v-for="ref in suggestions"
        :key="ref"
        :value="getRefValue(ref)"
      >
        {{ getRefValue(ref) }}
      </gl-filtered-search-suggestion>
    </template>
  </base-token>
</template>
