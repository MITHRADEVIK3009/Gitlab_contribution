<script>
import { GlFilteredSearch } from '@gitlab/ui';
import JobArtifactPipelineIidToken from '~/ci/artifacts/tokens/job_artifact_pipeline_iid_token.vue';

import { TOKEN_TYPE_PIPELINEIID, TOKEN_TITLE_PIPELINEIID, OPERATORS_IS } from '../constants';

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
      type: TOKEN_TYPE_PIPELINEIID,
      icon: 'labels',
      title: TOKEN_TITLE_PIPELINEIID,
      unique: true,
      token: JobArtifactPipelineIidToken,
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
          if (filter.type === TOKEN_TYPE_PIPELINEIID) {
            return {
              ...acc,
              pipelineIid: filter.value.data.trim(),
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
    @submit="submitSearch"
    @clear="clearSearch"
  />
</template>
