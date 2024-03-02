<script>
import {
  GlAlert,
  GlModal,
  GlFormSelect,
  GlFormInput,
  GlFormGroup,
  GlLoadingIcon,
} from '@gitlab/ui';
// eslint-disable-next-line no-restricted-imports
import { mapGetters, mapActions } from 'vuex';
import SafeHtml from '~/vue_shared/directives/safe_html';

export default {
  components: {
    GlModal,
    GlFormSelect,
    GlLoadingIcon,
    GlAlert,
    GlFormInput,
    GlFormGroup,
  },
  directives: {
    SafeHtml,
  },
  computed: {
    ...mapGetters('diffs', [
      'isBatchLoading',
      'isBatchLoadingError',
      'diffFiles',
      'suggestedReviewOrder',
    ]),
    selectOptions() {
      return this.diffFiles.map((_, index) => ({
        value: index + 1,
        text: `${index + 1}`,
      }));
    },
    diffFilesWithReviewOrder() {
      const idToOrder = new Map();
      const filesNotSeen = new Set(this.diffFiles.map((file) => file.new_path));

      this.suggestedReviewOrder.forEach((id, index) => {
        filesNotSeen.delete(id);
        idToOrder.set(id, index + 1);
      });

      let nextAvailableOrder = this.suggestedReviewOrder.length + 1;
      filesNotSeen.forEach((id) => {
        idToOrder.set(id, nextAvailableOrder);
        nextAvailableOrder += 1;
      });

      return this.diffFiles.map((file) => ({ file, order: idToOrder.get(file.new_path) }));
    },
    encodedOrder() {
      return JSON.stringify(this.suggestedReviewOrder);
    },
    actionPrimary() {
      const text = 'done';
      return { text };
    },
  },
  methods: {
    ...mapActions('diffs', ['setSuggestedReviewOrder']),
    setFileOrder(fileId, newOrder) {
      const oldOrder = this.diffFilesWithReviewOrder.find(
        ({ file: { new_path: newPath } }) => fileId === newPath,
      ).order;
      if (oldOrder === newOrder) {
        return;
      }

      const suggestedOrdering = new Array(this.diffFilesWithReviewOrder.length);

      this.diffFilesWithReviewOrder.forEach(({ file, order }) => {
        if (file.new_path === fileId) {
          suggestedOrdering[newOrder - 1] = file.new_path;
        } else if (order === newOrder) {
          suggestedOrdering[oldOrder - 1] = file.new_path;
        } else {
          suggestedOrdering[order - 1] = file.new_path;
        }
      });

      this.setSuggestedReviewOrder(suggestedOrdering);
    },
    setOrderFromEncodedOrder(encodedOrder) {
      let decodedOrder;
      try {
        decodedOrder = JSON.parse(encodedOrder);
      } catch (_) {
        return;
      }

      if (Array.isArray(decodedOrder) && decodedOrder.every((item) => typeof item === 'string')) {
        this.setSuggestedReviewOrder(decodedOrder);
      }
    },
  },
};
</script>

<template>
  <div>
    <gl-modal
      modal-id="suggest-review-order-modal"
      title="File Ordering"
      :action-primary="actionPrimary"
      :visible="false"
      :no-focus-on-show="false"
      no-fade=""
    >
      <gl-alert
        v-if="isBatchLoadingError"
        variant="danger"
        :dismissible="false"
        :primary-button-text="__('Reload page')"
        @primaryAction="reloadPage"
      >
        {{ __("Error: Couldn't load some or all of the changes.") }}
      </gl-alert>
      <div v-if="isBatchLoading && !isBatchLoadingError" class="loading">
        <gl-loading-icon size="lg" />
      </div>
      <template v-else>
        <gl-form-group
          :optional="false"
          description="Encoding of ordering"
          label-for="content-for-copy-paste"
        >
          <gl-form-input
            id="content-for-copy-paste"
            :value="encodedOrder"
            @change="setOrderFromEncodedOrder"
          />
        </gl-form-group>

        <div
          v-for="{ file, order } in diffFilesWithReviewOrder"
          :key="file.new_path"
          class="gl-display-flex gl-my-2"
        >
          <div class="gl-flex-grow-1">
            <span v-if="file.renamed_file">
              <strong
                v-safe-html="file.old_path_html"
                :title="file.old_path"
                class="file-title-name"
              ></strong>
              →
              <strong
                v-safe-html="file.new_path_html"
                :title="file.new_path"
                class="file-title-name"
              ></strong>
            </span>

            <!-- todo update file path -->
            <strong
              v-else
              :title="file.file_path"
              class="file-title-name"
              data-container="body"
              data-testid="file-name-content"
            >
              {{ file.file_path }}
            </strong>
          </div>

          <gl-form-select
            class="gl-mx-1"
            width="xs"
            :options="selectOptions"
            :value="order"
            @change="(order) => setFileOrder(file.new_path, order)"
          />
        </div>
      </template>
    </gl-modal>
  </div>
</template>
