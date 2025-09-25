<script>
import { GlFilteredSearchSuggestion } from '@gitlab/ui';
import { createAlert } from '~/alert';
import { __ } from '~/locale';
import BaseToken from '~/vue_shared/components/filtered_search_bar/tokens/base_token.vue';
import { stripQuotes } from '~/lib/utils/text_utility';
import getJobArtifactsPipelineIidQuery from './get_job_artifacts_pipeline_iid.query.graphql';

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
      pipelines: [],
      loading: false,
    };
  },
  computed: {
    defaultSuggestions() {
      return [];
    },
  },

  methods: {
    getPipelineValue(pipeline) {
      return pipeline.iid;
    },
    getActivePipeline(pipelines, data) {
      return pipelines.find(
        (pipeline) => this.getPipelineValue(pipeline).toString() === stripQuotes(data),
      );
    },
    fetchPipelines(searchTerm = '') {
      this.loading = true;

      const variables = {
        projectPath: this.projectPath,
      };

      if (searchTerm) {
        variables.pipelineIid = searchTerm;
      }
      this.$apollo
        .query({
          query: getJobArtifactsPipelineIidQuery,
          variables,
        })
        .then(({ data }) => {
          const nodes = data.project?.jobs?.nodes || [];
          this.pipelines = nodes
            .map((node) => node.pipeline)
            .filter(
              (pipeline, index, self) =>
                pipeline && index === self.findIndex((p) => p.iid === pipeline.iid),
            )
            .sort((a, b) => {
              const aVal = Number(this.getPipelineValue(a));
              const bVal = Number(this.getPipelineValue(b));
              return aVal - bVal;
            });
        })
        .catch(() => {
          createAlert({ message: __('There was a problem fetching pipelines.') });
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
    :default-suggestions="defaultSuggestions"
    :suggestions="pipelines"
    :suggestions-loading="loading"
    :get-active-token-value="getActivePipeline"
    :value-identifier="getPipelineValue"
    v-bind="$attrs"
    @fetch-suggestions="fetchPipelines"
    v-on="$listeners"
  >
    <template #view="{ viewTokenProps: { inputValue, activeTokenValue } }">
      {{ activeTokenValue ? getPipelineValue(activeTokenValue) : inputValue }}
    </template>
    <template #suggestions-list="{ suggestions }">
      <gl-filtered-search-suggestion
        v-for="pipeline in suggestions"
        :key="pipeline.id"
        :value="getPipelineValue(pipeline)"
      >
        {{ getPipelineValue(pipeline) }}
      </gl-filtered-search-suggestion>
    </template>
  </base-token>
</template>
