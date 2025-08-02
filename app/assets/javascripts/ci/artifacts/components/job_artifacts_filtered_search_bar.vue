<script>
import { GlFilteredSearch } from '@gitlab/ui';
import JobArtifactRefnameToken from '~/ci/artifacts/tokens/job_artifacts_refname_token.vue';

import { TOKEN_TYPE_REFNAME, TOKEN_TITLE_REFNAME, OPERATORS_IS } from '../constants';

export default {
  name: 'JobArtifactFilteredSearchBar',
  components: {
    GlFilteredSearch,
  },
  inject: {
    projectPath: {
      type: String,
      default: '',
    },
  },
  tokens: [
    {
      type: TOKEN_TYPE_REFNAME,
      icon: 'branch',
      title: TOKEN_TITLE_REFNAME,
      unique: true,
      token: JobArtifactRefnameToken,
      operators: OPERATORS_IS,
    },
  ],
  data() {
    return {
      filtersArray: [],
    };
  },
  computed: {
    tokens() {
      return this.$options.tokens;
    },
    internalFilter: {
      get() {
        return this.filtersArray;
      },
      set(value) {
        this.filtersArray = value;
      },
    },
  },
  methods: {
    formatFilters(filters) {
      return filters
        .filter((filter) => filter.value?.data)
        .reduce((acc, filter) => {
          if (filter.type === TOKEN_TYPE_REFNAME) {
            return {
              ...acc,
              refName: filter.value.data.trim(),
            };
          }

          return acc;
        }, {});
    },

    submitSearch() {
      this.emitUpdate();
    },
    clearSearch() {
      this.filtersArray = [];
      this.$emit('clear', false);
    },
    emitUpdate() {
      const formattedFilters = this.formatFilters(this.filtersArray);
      this.$emit('update', formattedFilters);
    },
  },
};
</script>

<template>
  <gl-filtered-search
    v-model="internalFilter"
    class="gl-min-w-0 gl-grow"
    :placeholder="__('Filter results')"
    :available-tokens="tokens"
    :search-text-option-label="__('Search for this text')"
    terms-as-tokens
    @submit="submitSearch"
    @clear="clearSearch"
  />
</template>
