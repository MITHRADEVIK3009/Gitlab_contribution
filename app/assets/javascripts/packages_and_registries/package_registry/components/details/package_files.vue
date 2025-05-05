<script>
import {
  GlAlert,
  GlLink,
  GlTable,
  GlDisclosureDropdown,
  GlDisclosureDropdownItem,
  GlButton,
  GlFormCheckbox,
  GlLoadingIcon,
  GlModal,
  GlSprintf,
  GlKeysetPagination,
  GlBadge,
  GlIcon,
} from '@gitlab/ui';
import * as Sentry from '~/sentry/sentry_browser_wrapper';
import { createAlert, VARIANT_SUCCESS, VARIANT_WARNING } from '~/alert';
import { numberToHumanSize } from '~/lib/utils/number_utils';
import { scrollToElement } from '~/lib/utils/common_utils';
import { __, s__ } from '~/locale';
import FileSha from '~/packages_and_registries/package_registry/components/details/file_sha.vue';
import Tracking from '~/tracking';
import { packageTypeToTrackCategory } from '~/packages_and_registries/package_registry/utils';
import FileIcon from '~/vue_shared/components/file_icon.vue';
import TimeAgoTooltip from '~/vue_shared/components/time_ago_tooltip.vue';
import {
  FETCH_PACKAGE_FILES_ERROR_MESSAGE,
  GRAPHQL_PACKAGE_FILES_PAGE_SIZE,
  REQUEST_DELETE_SELECTED_PACKAGE_FILE_TRACKING_ACTION,
  SELECT_PACKAGE_FILE_TRACKING_ACTION,
  DOWNLOAD_PACKAGE_ASSET_TRACKING_ACTION,
  CANCEL_DELETE_PACKAGE_FILE_TRACKING_ACTION,
  DELETE_PACKAGE_FILE_TRACKING_ACTION,
  REQUEST_DELETE_PACKAGE_FILE_TRACKING_ACTION,
  TRACKING_LABEL_PACKAGE_ASSET,
  TRACKING_ACTION_EXPAND_PACKAGE_ASSET,
  DELETE_PACKAGE_FILE_ERROR_MESSAGE,
  DELETE_PACKAGE_FILE_SUCCESS_MESSAGE,
  DELETE_PACKAGE_FILES_ERROR_MESSAGE,
  DELETE_PACKAGE_FILES_SUCCESS_MESSAGE,
  DELETE_PACKAGE_FILES_TRACKING_ACTION,
  DELETE_ALL_PACKAGE_FILES_MODAL_CONTENT,
  DELETE_LAST_PACKAGE_FILE_MODAL_CONTENT,
} from '~/packages_and_registries/package_registry/constants';
import CrudComponent from '~/vue_shared/components/crud_component.vue';
import getPackageFilesQuery from '~/packages_and_registries/package_registry/graphql/queries/get_package_files.query.graphql';
import destroyPackageFilesMutation from '~/packages_and_registries/package_registry/graphql/mutations/destroy_package_files.mutation.graphql';

export default {
  name: 'PackageFiles',
  components: {
    GlAlert,
    GlLink,
    GlTable,
    GlDisclosureDropdown,
    GlDisclosureDropdownItem,
    GlFormCheckbox,
    GlButton,
    GlLoadingIcon,
    GlModal,
    GlKeysetPagination,
    GlSprintf,
    GlBadge,
    FileIcon,
    TimeAgoTooltip,
    FileSha,
    CrudComponent,
    GlIcon,
  },
  mixins: [Tracking.mixin()],
  trackingActions: {
    DELETE_PACKAGE_FILE_TRACKING_ACTION,
    REQUEST_DELETE_PACKAGE_FILE_TRACKING_ACTION,
    CANCEL_DELETE_PACKAGE_FILE_TRACKING_ACTION,
    DOWNLOAD_PACKAGE_ASSET_TRACKING_ACTION,
  },
  props: {
    canDelete: {
      type: Boolean,
      required: false,
      default: false,
    },
    deleteAllFiles: {
      type: Boolean,
      required: false,
      default: false,
    },
    packageId: {
      type: String,
      required: true,
    },
    packageType: {
      type: String,
      required: true,
    },
    projectPath: {
      type: String,
      required: true,
    },
  },
  apollo: {
    packageFiles: {
      query: getPackageFilesQuery,
      variables() {
        return this.queryVariables;
      },
      update(data) {
        return data.package?.packageFiles?.nodes ?? [];
      },
      result({ data }) {
        const { packageFiles } = data?.package ?? {};
        if (packageFiles?.pageInfo) {
          this.pageInfo = packageFiles.pageInfo;
        }

        this.$nextTick(() => {
          this.expandGroups();
        });
      },
      error(error) {
        this.fetchPackageFilesError = true;
        Sentry.captureException(error);
      },
    },
  },
  data() {
    return {
      fetchPackageFilesError: false,
      filesToDelete: [],
      packageFiles: [],
      mutationLoading: false,
      selectedReferences: [],
      pageInfo: {},
      expandedRows: [],
    };
  },
  computed: {
    areFilesSelected() {
      return this.selectedReferences.length > 0;
    },
    areAllFilesSelected() {
      return this.packageFiles.length > 0 && this.packageFiles.every(this.isSelected);
    },
    hasSelectedSomeFiles() {
      return this.areFilesSelected && !this.areAllFilesSelected;
    },
    isLoading() {
      return this.$apollo.queries.packageFiles.loading || this.mutationLoading;
    },
    isLastPage() {
      return !this.pageInfo.hasPreviousPage && !this.pageInfo.hasNextPage;
    },
    isConanPackage() {
      return this.packageType.toUpperCase() === 'CONAN';
    },
    filesTableRows() {
      return this.tableItems || [];
    },
    filesTableHeaderFields() {
      return [
        {
          key: 'checkbox',
          label: __('Select all'),
          thClass: 'gl-w-4',
          hide: !this.canDelete,
        },
        {
          key: 'name',
          label: __('Name'),
        },
        {
          key: 'size',
          label: __('Size'),
        },
        {
          key: 'created',
          label: __('Created'),
        },
        {
          key: 'actions',
          label: '',
          hide: !this.canDelete,
          thClass: 'gl-w-4',
          tdClass: 'gl-text-right',
        },
      ].filter((c) => !c.hide);
    },
    queryVariables() {
      return {
        id: this.packageId,
        first: GRAPHQL_PACKAGE_FILES_PAGE_SIZE,
      };
    },
    tracking() {
      return {
        category: packageTypeToTrackCategory(this.packageType),
      };
    },
    refetchQueriesData() {
      return [
        {
          query: getPackageFilesQuery,
          variables: this.queryVariables,
        },
      ];
    },
    modalAction() {
      return this.hasOneItem(this.filesToDelete)
        ? this.$options.modal.fileDeletePrimaryAction
        : this.$options.modal.filesDeletePrimaryAction;
    },
    modalTitle() {
      return this.hasOneItem(this.filesToDelete)
        ? this.$options.i18n.deleteFileModalTitle
        : this.$options.i18n.deleteFilesModalTitle;
    },
    modalDescription() {
      return this.hasOneItem(this.filesToDelete)
        ? this.$options.i18n.deleteFileModalContent
        : this.$options.i18n.deleteFilesModalContent;
    },
    tableItems() {
      if (!this.packageFiles?.length) return [];

      const tree = this.isConanPackage ? this.buildConanTree() : this.buildSimpleTree();

      return this.transformTreeToComponent(tree);
    },
  },
  methods: {
    formatSize(size) {
      return numberToHumanSize(size);
    },
    hasDetails(item) {
      return item.fileSha256 || item.fileMd5 || item.fileSha1;
    },
    trackToggleDetails(detailsShowing) {
      if (!detailsShowing) {
        this.track(TRACKING_ACTION_EXPAND_PACKAGE_ASSET, { label: TRACKING_LABEL_PACKAGE_ASSET });
      }
    },
    updateSelectedReferences(selection) {
      this.track(SELECT_PACKAGE_FILE_TRACKING_ACTION);
      this.selectedReferences = selection.filter((item) => item.isFile);
    },
    isSelected(packageFile) {
      return this.selectedReferences.find((reference) => reference.id === packageFile.id);
    },
    handleFileDeleteSelected() {
      this.track(REQUEST_DELETE_SELECTED_PACKAGE_FILE_TRACKING_ACTION);
      this.handleFileDelete(this.selectedReferences);
    },
    async deletePackageFiles(ids) {
      this.mutationLoading = true;
      try {
        const { data } = await this.$apollo.mutate({
          mutation: destroyPackageFilesMutation,
          variables: {
            projectPath: this.projectPath,
            ids,
          },
          awaitRefetchQueries: true,
          refetchQueries: this.refetchQueriesData,
        });
        if (data?.destroyPackageFiles?.errors[0]) {
          throw data.destroyPackageFiles.errors[0];
        }
        createAlert({
          message: this.hasOneItem(ids)
            ? DELETE_PACKAGE_FILE_SUCCESS_MESSAGE
            : DELETE_PACKAGE_FILES_SUCCESS_MESSAGE,
          variant: VARIANT_SUCCESS,
        });
      } catch (error) {
        createAlert({
          message: this.hasOneItem(ids)
            ? DELETE_PACKAGE_FILE_ERROR_MESSAGE
            : DELETE_PACKAGE_FILES_ERROR_MESSAGE,
          variant: VARIANT_WARNING,
          captureError: true,
          error,
        });
      } finally {
        this.mutationLoading = false;
        this.filesToDelete = [];
        this.selectedReferences = [];
      }
    },
    handleFileDelete(files) {
      this.track(REQUEST_DELETE_PACKAGE_FILE_TRACKING_ACTION);
      if (!this.deleteAllFiles && files.length === this.packageFiles.length && this.isLastPage) {
        this.$emit(
          'delete-all-files',
          this.hasOneItem(files)
            ? DELETE_LAST_PACKAGE_FILE_MODAL_CONTENT
            : DELETE_ALL_PACKAGE_FILES_MODAL_CONTENT,
        );
      } else {
        this.filesToDelete = files;
        this.$refs.deleteFilesModal.show();
      }
    },
    hasOneItem(items) {
      return items.length === 1;
    },
    confirmFilesDelete() {
      if (this.hasOneItem(this.filesToDelete)) {
        this.track(DELETE_PACKAGE_FILE_TRACKING_ACTION);
      } else {
        this.track(DELETE_PACKAGE_FILES_TRACKING_ACTION);
      }
      this.deletePackageFiles(this.filesToDelete.map((file) => file.id));
    },
    fetchPreviousFilesPage() {
      return this.$apollo.queries.packageFiles
        .fetchMore({
          variables: {
            first: null,
            last: GRAPHQL_PACKAGE_FILES_PAGE_SIZE,
            before: this.pageInfo.startCursor,
          },
        })
        .then(() => {
          this.scrollAndFocus();
        });
    },
    fetchNextFilesPage() {
      return this.$apollo.queries.packageFiles
        .fetchMore({
          variables: {
            first: GRAPHQL_PACKAGE_FILES_PAGE_SIZE,
            last: null,
            after: this.pageInfo.endCursor,
          },
        })
        .then(() => {
          this.scrollAndFocus();
        });
    },
    scrollAndFocus() {
      scrollToElement(this.$el);

      // get first focusable row
      const focusable = this.$el.querySelector('tbody tr');
      if (focusable) {
        focusable.focus();
      }
    },
    refetchPackageFiles() {
      this.$apollo.getClient().refetchQueries({ include: [getPackageFilesQuery] });
    },
    toggleRow(item) {
      if (item.isGroup) {
        const index = this.expandedRows.indexOf(item.groupId);
        if (index !== -1) {
          this.expandedRows.splice(index, 1);
        } else {
          this.expandedRows.push(item.groupId);
        }
      }
    },
    isRowExpanded(groupId) {
      return this.expandedRows.includes(groupId);
    },
    getIndentClass(level) {
      const paddingClasses = {
        0: 'gl-pl-0',
        1: 'gl-pl-4',
        2: 'gl-pl-8',
        3: 'gl-pl-12',
        4: 'gl-pl-16',
      };
      return paddingClasses[level] || 'gl-pl-0';
    },
    expandGroups() {
      if (!this.packageFiles?.length) return;

      try {
        if (!this.isConanPackage) return;

        // For Conan packages, only expand the first level (recipe revisions)
        const recipeRevisions = new Set();

        this.packageFiles.forEach((file) => {
          const recipeRevision = file.fileMetadata?.recipeRevision || '0';
          if (recipeRevision !== '0') {
            recipeRevisions.add(recipeRevision);
          }
        });

        // Add recipe revision IDs to expandedRows
        this.expandedRows = Array.from(recipeRevisions);
      } catch (error) {
        createAlert({
          message: this.$options.i18n.errorExpandingGroups,
          variant: VARIANT_WARNING,
          captureError: true,
          error,
        });
      }
    },
    getGroupFiles(item) {
      if (!item.isGroup || !item.groupId) return [];

      const allFiles = [];

      this.tableItems.forEach((tableItem) => {
        if (tableItem.isFile && tableItem.parentId === item.groupId) {
          allFiles.push(tableItem);
        }

        if (tableItem.isGroup && tableItem.parentId === item.groupId) {
          const subgroupFiles = this.getGroupFiles(tableItem);
          allFiles.push(...subgroupFiles);
        }
      });

      return allFiles;
    },
    isGroupSelected(item) {
      if (!item.isGroup) return false;

      const groupFiles = this.getGroupFiles(item);
      if (groupFiles.length === 0) return false;

      return groupFiles.every((file) => this.isSelected(file));
    },
    isGroupIndeterminate(item) {
      if (!item.isGroup) return false;

      const groupFiles = this.getGroupFiles(item);
      if (groupFiles.length === 0) return false;

      const selectedCount = groupFiles.filter((file) => this.isSelected(file)).length;

      return selectedCount > 0 && selectedCount < groupFiles.length;
    },
    toggleGroupSelection(item, selected) {
      if (!item.isGroup) return;

      const groupFiles = this.getGroupFiles(item);

      if (groupFiles.length === 0) return;

      this.$nextTick(() => {
        const allCheckboxes = document.querySelectorAll('[id^="file-checkbox-"]');

        this.tableItems.forEach((tableItem, index) => {
          if (tableItem.isFile && groupFiles.some((f) => f.id === tableItem.id)) {
            const isCurrentlySelected = this.isSelected(tableItem);

            if (isCurrentlySelected !== selected) {
              const checkbox = allCheckboxes[index];
              if (checkbox) {
                checkbox.click();
              }
            }
          }
        });
      });

      this.track(SELECT_PACKAGE_FILE_TRACKING_ACTION);
    },
    addGroup({ result, id, name, level, parentId, label, fileCount }) {
      result.push({
        id,
        groupId: id,
        fileName: name,
        isGroup: true,
        level,
        expanded: this.isRowExpanded(id),
        badge: label,
        parentId,
        fileCount,
      });
    },

    addFiles({ result, files, level, parentId }) {
      files.forEach((file) => {
        result.push({
          ...file,
          size: this.formatSize(file.size),
          showDetails: false,
          isFile: true,
          parentId,
          level,
        });
      });
    },

    processGroup({ result, group, groupId, level, parentId }) {
      // Calculate total file count
      const fileCount =
        group.files.length +
        Object.values(group.subgroups || {}).reduce(
          (count, subgroup) =>
            count +
            subgroup.files.length +
            Object.values(subgroup.subgroups || {}).reduce((c, sub) => c + sub.files.length, 0),
          0,
        );

      // Add the group
      this.addGroup({
        result,
        id: groupId,
        name: group.name,
        level,
        parentId,
        label: group.label,
        fileCount,
      });

      // If group is expanded, process its contents
      if (this.isRowExpanded(groupId)) {
        // Add files directly in this group
        this.addFiles({ result, files: group.files, level: level + 1, parentId: groupId });

        // Process subgroups
        if (group.subgroups) {
          Object.entries(group.subgroups).forEach(([key, subgroup]) => {
            const subgroupId = `${groupId}-${key}`;
            this.processGroup({
              result,
              group: subgroup,
              groupId: subgroupId,
              level: level + 1,
              parentId: groupId,
            });
          });
        }
      }
    },

    // Conan-specific tree building
    buildConanTree() {
      const tree = {
        files: [],
        subgroups: {},
      };

      this.packageFiles.forEach((file) => {
        const metadata = file.fileMetadata || {};
        const recipeRevision = metadata.recipeRevision || '0';
        const packageReference = metadata.conanPackageReference;
        const packageRevision = metadata.packageRevision || '0';

        let node = tree;

        // Handle recipe revision
        if (recipeRevision !== '0') {
          if (!node.subgroups[recipeRevision]) {
            node.subgroups[recipeRevision] = {
              name: recipeRevision,
              label: this.$options.i18n.recipeRevision,
              files: [],
              subgroups: {},
            };
          }
          node = node.subgroups[recipeRevision];
        }

        // Handle package reference
        if (packageReference) {
          if (!node.subgroups[packageReference]) {
            node.subgroups[packageReference] = {
              name: packageReference,
              label: this.$options.i18n.packageReference,
              files: [],
              subgroups: {},
            };
          }
          node = node.subgroups[packageReference];

          // Handle package revision
          if (packageRevision !== '0') {
            if (!node.subgroups[packageRevision]) {
              node.subgroups[packageRevision] = {
                name: packageRevision,
                label: this.$options.i18n.packageRevision,
                files: [],
                subgroups: {},
              };
            }
            node = node.subgroups[packageRevision];
          }
        }

        // Add file to the correct node
        node.files.push(file);
      });

      return tree;
    },

    // Simple tree for other packages
    buildSimpleTree() {
      return {
        files: this.packageFiles,
        subgroups: {},
      };
    },

    // Transform tree to component format
    transformTreeToComponent(tree) {
      const result = [];

      // Add top-level files
      this.addFiles({ result, files: tree.files, level: 0, parentId: null });

      // Process subgroups
      Object.entries(tree.subgroups).forEach(([key, subgroup]) => {
        this.processGroup({ result, group: subgroup, groupId: key, level: 0, parentId: null });
      });

      return result;
    },
  },
  i18n: {
    deleteFile: s__('PackageRegistry|Delete asset'),
    deleteFileModalTitle: s__('PackageRegistry|Delete package asset'),
    deleteFileModalContent: s__(
      'PackageRegistry|You are about to delete %{filename}. This is a destructive action that may render your package unusable. Are you sure?',
    ),
    deleteFilesModalTitle: s__('PackageRegistry|Delete %{count} assets'),
    deleteFilesModalContent: s__(
      'PackageRegistry|You are about to delete %{count} assets. This operation is irreversible.',
    ),
    deleteSelected: s__('PackageRegistry|Delete selected'),
    moreActionsText: __('More actions'),
    fetchPackageFilesErrorMessage: FETCH_PACKAGE_FILES_ERROR_MESSAGE,
    expand: __('Expand'),
    collapse: __('Collapse'),
    files: __('files'),
    recipeRevision: s__('PackageRegistry|Recipe Revision'),
    packageReference: s__('PackageRegistry|Package Reference'),
    packageRevision: s__('PackageRegistry|Package Revision'),
    errorExpandingGroups: s__('PackageRegistry|Error expanding groups'),
  },
  modal: {
    fileDeletePrimaryAction: {
      text: __('Delete'),
      attributes: { variant: 'danger', category: 'primary' },
    },
    filesDeletePrimaryAction: {
      text: s__('PackageRegistry|Permanently delete assets'),
      attributes: { variant: 'danger', category: 'primary' },
    },
    cancelAction: {
      text: __('Cancel'),
    },
  },
};
</script>

<template>
    <crud-component
      :title="__('Assets')"
      :count="packageFiles.length"
      icon="doc-compressed"
      class="gl-mt-5"
    >
      <template #actions>
        <gl-button
          v-if="!fetchPackageFilesError && canDelete"
          :disabled="isLoading || !areFilesSelected"
          category="secondary"
          variant="danger"
          size="small"
          data-testid="delete-selected"
          @click="handleFileDeleteSelected"
        >
          {{ $options.i18n.deleteSelected }}
        </gl-button>
      </template>

      <gl-alert
        v-if="fetchPackageFilesError"
        variant="danger"
        @dismiss="fetchPackageFilesError = false"
      >
        {{ $options.i18n.fetchPackageFilesErrorMessage }}
      </gl-alert>
      <template v-else>
        <gl-loading-icon v-if="isLoading" size="lg" class="gl-my-5" />

        <gl-table
          v-else
          ref="table"
          :fields="filesTableHeaderFields"
          :items="tableItems"
          show-empty
          selectable
          select-mode="multi"
          selected-variant="primary"
          stacked="sm"
          :tbody-tr-attr="{ 'data-testid': 'file-row' }"
          @row-selected="updateSelectedReferences"
        >
        <template #table-busy>
          <gl-loading-icon size="lg" class="gl-my-5" />
        </template>
          <template #head(checkbox)="{ selectAllRows, clearSelected }">
            <gl-form-checkbox
              v-if="canDelete"
              class="gl-min-h-0"
              data-testid="package-files-checkbox-all"
              :checked="areAllFilesSelected"
              :indeterminate="hasSelectedSomeFiles"
              @change="areAllFilesSelected ? clearSelected() : selectAllRows()"
            />
          </template>

          <template #cell(checkbox)="{ rowSelected, selectRow, unselectRow, item, index }">
            <gl-form-checkbox
              v-if="canDelete"
              :id="`file-checkbox-${index}`"
              :checked="item.isFile ? rowSelected : isGroupSelected(item)"
              :indeterminate="item.isGroup && isGroupIndeterminate(item)"
              class="gl-min-h-0"
              data-testid="package-files-checkbox"
              @change="
                item.isFile
                  ? rowSelected
                    ? unselectRow()
                    : selectRow()
                  : toggleGroupSelection(item, !isGroupSelected(item))
              "
            />
          </template>

          <template #cell(name)="{ item }">
            <div
              :class="getIndentClass(item.level || 0)"
              class="gl-display-flex gl-align-items-center"
            >
              <template v-if="item.isGroup">
                <gl-button
                  :icon="item.expanded ? 'chevron-down' : 'chevron-right'"
                  size="small"
                  category="tertiary"
                  class="gl-mr-2"
                  :aria-label="item.expanded ? $options.i18n.collapse : $options.i18n.expand"
                  @click="toggleRow(item)"
                />
                <span class="gl-font-bold">{{ item.fileName }}</span>
                <gl-badge v-if="item.badge" size="sm" class="gl-ml-2" variant="info">{{
                  item.badge
                }}</gl-badge>
                <span v-if="item.fileCount" class="gl-ml-2 gl-font-sm gl-align-items-center gl-display-inline-flex">
                  <gl-icon name="doc-compressed" class="gl-mr-1" />
                  {{ item.fileCount }}
                </span>
              </template>

              <template v-else>
                <gl-button
                  v-if="hasDetails(item)"
                  :icon="item.showDetails ? 'chevron-up' : 'chevron-down'"
                  :aria-label="item.showDetails ? __('Collapse') : __('Expand')"
                  data-testid="toggle-details-button"
                  category="tertiary"
                  class="!-gl-mt-2"
                  size="small"
                  @click="
                    item.showDetails = !item.showDetails;
                    trackToggleDetails(item.showDetails);
                  "
                />
                <gl-link
                  :href="item.downloadPath"
                  class="gl-text-subtle"
                  data-testid="download-link"
                  @click="track($options.trackingActions.DOWNLOAD_PACKAGE_ASSET_TRACKING_ACTION)"
                >
                  <file-icon
                    :file-name="item.fileName"
                    css-classes="gl-relative file-icon"
                    class="gl-relative gl-mr-1"
                  />
                  <span>{{ item.fileName }}</span>
                </gl-link>
              </template>
            </div>
          </template>

          <template #cell(size)="{ item }">
            <span v-if="item.isFile">{{ item.size }}</span>
          </template>

          <template #cell(created)="{ item }">
            <time-ago-tooltip v-if="item.isFile" :time="item.createdAt" />
          </template>

          <template #cell(actions)="{ item }">
            <gl-disclosure-dropdown
              v-if="canDelete && item.isFile"
              category="tertiary"
              icon="ellipsis_v"
              placement="bottom-end"
              class="!-gl-my-3"
              :toggle-text="$options.i18n.moreActionsText"
              text-sr-only
              no-caret
            >
              <gl-disclosure-dropdown-item
                data-testid="delete-file"
                variant="danger"
                @action="handleFileDelete([item])"
              >
                <template #list-item>
                  {{ $options.i18n.deleteFile }}
                </template>
              </gl-disclosure-dropdown-item>
            </gl-disclosure-dropdown>
          </template>

          <template #row-details="{ item }">
            <div
              v-if="item.isFile"
              class="gl-flex gl-grow gl-flex-col gl-rounded-base gl-bg-subtle gl-shadow-inner-1-gray-100"
            >
              <file-sha
                v-if="item.fileSha256"
                data-testid="sha-256"
                title="SHA-256"
                :sha="item.fileSha256"
              />
              <file-sha v-if="item.fileMd5" data-testid="md5" title="MD5" :sha="item.fileMd5" />
              <file-sha v-if="item.fileSha1" data-testid="sha-1" title="SHA-1" :sha="item.fileSha1" />
            </div>
          </template>
        </gl-table>
      </template>

      <template #pagination>
        <gl-keyset-pagination
          :disabled="isLoading"
          v-bind="pageInfo"
          class="gl-mt-3"
          @prev="fetchPreviousFilesPage"
          @next="fetchNextFilesPage"
        />
      </template>

      <template #footer>
          <slot name="upload" :refetch="refetchPackageFiles"></slot>
      </template>

    <gl-modal
      ref="deleteFilesModal"
      size="sm"
      modal-id="delete-files-modal"
      :action-primary="modalAction"
      :action-cancel="$options.modal.cancelAction"
      data-testid="delete-files-modal"
      @primary="confirmFilesDelete"
      @canceled="track($options.trackingActions.CANCEL_DELETE_PACKAGE_FILE)"
    >
      <template #modal-title>
        <gl-sprintf :message="modalTitle">
          <template #count>
            {{ filesToDelete.length }}
          </template>
        </gl-sprintf>
      </template>

      <gl-sprintf :message="modalDescription">
        <template #filename>
          <strong>{{ filesToDelete[0].fileName }}</strong>
        </template>

        <template #count>
          {{ filesToDelete.length }}
        </template>
      </gl-sprintf>
    </gl-modal>
  </crud-component>
</template>
