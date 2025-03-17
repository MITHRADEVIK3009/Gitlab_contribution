<script>
import { createAlert } from '~/alert';
import { __ } from '~/locale';
import { STATUS_CLOSED, STATUS_MERGED, STATUS_OPEN } from '~/issues/constants';
import RelatedIssuableItem from '~/issuable/components/related_issuable_item.vue';
import CrudComponent from '~/vue_shared/components/crud_component.vue';
import { getIdFromGraphQLId } from '~/graphql_shared/utils';
import queryMergeRequestStack from '../queries/merge_request_stack.query.graphql';

export default {
  name: 'MergeRequestStack',
  apollo: {
    mergeRequests: {
      query: queryMergeRequestStack,
      variables() {
        return {
          projectPath: this.projectPath,
          iid: this.iid,
        };
      },
      update({ data }) {
        return data.project.mergeRequest.sourceMergeRequests.nodes.concat(
          [data.project.mergeRequest],
          data.project.mergeRequest.targetMergeRequests.nodes,
        );
      },
      error() {
        createAlert({
          message: __(
            'Something went wrong while fetching the merge request stack. Refresh the page to try again.',
          ),
        });
      },
    },
  },
  components: {
    CrudComponent,
    RelatedIssuableItem,
  },
  props: {
    projectPath: {
      type: String,
      required: true,
    },
    iid: {
      type: String,
      required: true,
    },
  },
  data() {
    return {
      mergeRequests: [],
    };
  },
  computed: {
    isLoading() {
      return this.$apollo.queries.mergeRequests.loading;
    },
  },
  methods: {
    idKey(mergeRequest) {
      return getIdFromGraphQLId(mergeRequest.id);
    },
    displayReference(mergeRequest) {
      const { fullPath } = mergeRequest.project;

      return `${this.projectPath !== fullPath ? fullPath : ''}${mergeRequest.reference}`;
    },
    iconName(mergeRequest) {
      switch (mergeRequest.state) {
        case STATUS_OPEN:
          return 'merge-request-open';
        case STATUS_CLOSED:
          return 'merge-request-close-m';
        case STATUS_MERGED:
          return 'merge';
        default:
          return null;
      }
    },
    iconVariant(mergeRequest) {
      if (this.isCurrent(mergeRequest)) {
        return 'current';
      }

      return null;
    },
    isCurrent(mergeRequest) {
      return mergeRequest.iid === this.iid && mergeRequest.project.fullPath === this.projectPath;
    },
  },
};
</script>

<template>
  <crud-component
    v-if="isLoading || mergeRequests.length"
    anchor-id="merge-request-stack"
    :is-loading="isLoading"
    :title="__('Stack')"
    icon="merge-request"
    :count="mergeRequests.length"
    is-collapsible
  >
    <ul class="content-list related-items-list !-gl-mx-3 !gl-my-3">
      <li v-for="mr in mergeRequests" :key="mr.id" class="!gl-border-b-0 !gl-py-0">
        <related-issuable-item
          :id-key="idKey(mr)"
          :display-reference="displayReference(mr)"
          :title="mr.title"
          :milestone="mr.milestone"
          :assignees="mr.assignees.nodes"
          :created-at="mr.createdAt"
          :merged-at="mr.mergedAt"
          :path="mr.webUrl"
          :state="mr.state"
          :pipeline-status="mr.headPipeline && mr.headPipeline.detailedStatus"
          :icon-name-override="iconName(mr)"
          :icon-variant-override="iconVariant(mr)"
          :is-active="isCurrent(mr)"
          path-id-separator="!"
          is-merge-request
        />
      </li>
    </ul>
  </crud-component>
</template>
