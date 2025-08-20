<script>
import {
  GlDisclosureDropdown,
  GlDisclosureDropdownItem,
  GlModalDirective,
  GlTooltipDirective,
} from '@gitlab/ui';
import { s__, __ } from '~/locale';
import WorkItemCsvImportModal from './work_items_csv_import_modal.vue';

export default {
  importModalId: 'work-item-import-modal',
  components: {
    GlDisclosureDropdown,
    GlDisclosureDropdownItem,
    WorkItemCsvImportModal,
  },
  i18n: {
    importAsCsv: s__('WorkItem|Import as CSV'),
    importFromJira: s__('WorkItem|Import from Jira'),
  },
  directives: {
    GlModal: GlModalDirective,
    GlTooltip: GlTooltipDirective,
  },
  inject: {
    showImportButton: {
      default: false,
    },
    projectImportJiraPath: {
      default: null,
    },
  },
  props: {
    workItemCount: {
      type: Number,
      required: false,
      default: undefined,
    },
    queryVariables: {
      type: Object,
      required: false,
      default: () => ({}),
    },
  },
  data() {
    return {
      showTooltip: false,
    };
  },
  computed: {
    importFromJira() {
      return {
        text: this.$options.i18n.importFromJira,
        href: this.projectImportJiraPath,
      };
    },
    importAsCSV() {
      return {
        text: this.$options.i18n.importAsCSV,
      };
    },
    dropdownTooltip() {
      return !this.showTooltip ? __('Actions') : '';
    },
    showImportExportDropdown() {
      return this.showImportButton || this.projectImportJiraPath;
    },
  },
  methods: {
    showDropdown() {
      this.showTooltip = true;
    },
    hideDropdown() {
      this.showTooltip = false;
    },
  },
};
</script>

<template>
  <gl-disclosure-dropdown
    v-if="showImportExportDropdown"
    v-gl-tooltip
    category="tertiary"
    icon="ellipsis_v"
    no-caret
    toggle-text="Actions"
    :title="dropdownTooltip"
    text-sr-only
    data-testid="work-items-list-more-actions-dropdown"
    toggle-class="!gl-m-0 gl-h-full"
    class="!gl-w-7"
    @shown="showDropdown"
    @hidden="hideDropdown"
  >
    <gl-disclosure-dropdown-item
      v-if="projectImportJiraPath"
      data-testid="import-from-jira-link"
      :item="importFromJira"
    />

    <gl-disclosure-dropdown-item
      v-if="showImportButton"
      v-gl-modal="$options.importModalId"
      data-testid="import-as-csv-button"
      :item="importAsCSV"
    />

    <work-item-csv-import-modal
      v-if="showImportButton"
      :modal-id="$options.importModalId"
      :work-item-count="workItemCount"
      :query-variables="queryVariables"
    />
  </gl-disclosure-dropdown>
</template>
