<script>
import { GlModal, GlFormGroup } from '@gitlab/ui';
import { createAlert } from '~/alert';
import { __, sprintf } from '~/locale';
import workItemsCsvImportMutation from '../graphql/work_items_csv_import.mutation.graphql';

export default {
  i18n: {
    maximumFileSizeText: __('The maximum file size allowed is %{size}.'),
    importWorkItemsText: __('Import work items'),
    uploadCsvFileText: __('Upload CSV file'),
    mainText: __(
      "Your work items will be imported in the background. Once finished, you'll get a confirmation email.",
    ),
    helpText: __(
      'It must have a header row and at least two columns: the first column is the work item title and the second column is the work item description. The separator is automatically detected.',
    ),
  },
  actionPrimary: {
    text: __('Import work items'),
  },
  actionCancel: {
    text: __('Cancel'),
  },
  components: {
    GlModal,
    GlFormGroup,
  },
  inject: {
    maxAttachmentSize: {
      default: 0,
    },
  },
  props: {
    modalId: {
      type: String,
      required: true,
    },
    fullPath: {
      type: String,
      required: true,
    },
  },
  data() {
    return {
      isImporting: false,
      selectedFile: null,
    };
  },
  computed: {
    maxFileSizeText() {
      return sprintf(this.$options.i18n.maximumFileSizeText, { size: this.maxAttachmentSize });
    },
    actionPrimaryWithLoading() {
      return {
        ...this.$options.actionPrimary,
        attributes: {
          loading: this.isImporting,
          'data-testid': 'import-work-items-button',
        },
      };
    },
  },
  methods: {
    onFileChange(event) {
      const file = event.target.files[0];
      this.selectedFile = file || null;
    },
    async importWorkItems() {
      if (!this.selectedFile) {
        createAlert({
          message: __('Please select a file to import.'),
        });
        return;
      }

      this.isImporting = true;

      try {
        const { data } = await this.$apollo.mutate({
          mutation: workItemsCsvImportMutation,
          variables: {
            input: {
              projectPath: this.fullPath,
              file: this.selectedFile,
            },
          },
        });

        const { message, errors } = data.workItemsCsvImport;

        if (errors.length) {
          createAlert({
            message: errors.join(', '),
          });
        } else if (message) {
          createAlert({
            message,
            variant: 'success',
          });
          this.$refs.modal?.hide();
          this.selectedFile = null;
          if (this.$refs.fileInput) {
            this.$refs.fileInput.value = '';
          }
        }
      } catch (error) {
        createAlert({
          message: __('An error occurred while importing work items.'),
        });
      } finally {
        this.isImporting = false;
      }
    },
  },
};
</script>

<template>
  <gl-modal
    ref="modal"
    :modal-id="modalId"
    :title="$options.i18n.importWorkItemsText"
    :action-primary="actionPrimaryWithLoading"
    :action-cancel="$options.actionCancel"
    data-testid="import-work-items-modal"
    @primary="importWorkItems"
  >
    <p>{{ $options.i18n.mainText }}</p>
    <gl-form-group :label="$options.i18n.uploadCsvFileText" class="gl-truncate" label-for="file">
      <input
        id="file"
        ref="fileInput"
        type="file"
        name="file"
        accept=".csv,text/csv"
        @change="onFileChange"
      />
    </gl-form-group>
    <p class="gl-text-subtle">
      {{ $options.i18n.helpText }}
      {{ maxFileSizeText }}
    </p>
  </gl-modal>
</template>
