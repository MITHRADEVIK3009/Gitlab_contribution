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
    };
  },
  computed: {
    areFilesSelected() {
      return this.selectedReferences.length > 0;
    },
    areAllFilesSelected() {
      return this.packageFiles.length > 0 && this.packageFiles.every(this.isSelected);
    },
    tableRows() {
      if (!this.packageFiles?.length) return [];

      return this.isConanPackage ? this.buildConanRows() : this.buildSimpleRows();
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
    getIndentClass(level) {
      const paddingClasses = {
        0: 'gl-pl-0',
        1: 'gl-pl-6',
        2: 'gl-pl-9',
        3: 'gl-pl-11-5',
      };
      return paddingClasses[level] || 'gl-pl-0';
    },
    isGroupSelected(item) {
      if (!item.isGroup || !item.files) return false;
      if (item.files.length === 0) return false;
      return item.files.every((file) => this.isSelected(file));
    },
    isGroupIndeterminate(item) {
      if (!item.isGroup || !item.files) return false;
      if (item.files.length === 0) return false;
      const selectedCount = item.files.filter((file) => this.isSelected(file)).length;
      return selectedCount > 0 && selectedCount < item.files.length;
    },
    toggleGroupSelection(item, selected) {
      if (!item.isGroup || !item.files) return;
      if (item.files.length === 0) return;

      this.$nextTick(() => {
        const allCheckboxes = document.querySelectorAll('[id^="file-checkbox-"]');
        this.tableRows.forEach((tableItem, index) => {
          if (tableItem.isFile && item.files.some((f) => f.id === tableItem.id)) {
            const isCurrentlySelected = this.isSelected(tableItem);
            if (selected && isCurrentlySelected) {
              allCheckboxes[index]?.click();
            } else if (!selected && !isCurrentlySelected) {
              allCheckboxes[index]?.click();
            }
          }
        });
      });

      this.track(SELECT_PACKAGE_FILE_TRACKING_ACTION);
    },
    buildConanRows() {
      const rows = [];
      const recipeRevisions = new Map();
      const packageReferences = new Map();
      const packageRevisions = new Map();

      const sortedFiles = this.sortConanFiles();

      sortedFiles.forEach((file) => {
        const { recipeRevisionId, packageReferenceId, packageRevisionId } =
          this.getFileMetadataIds(file);

        this.ensureGroupsExist({
          file,
          rows,
          recipeRevisions,
          packageReferences,
          packageRevisions,
        });

        const fileRow = this.createFileRow(file);

        if (recipeRevisionId) {
          const recipeRow = recipeRevisions.get(recipeRevisionId);
          recipeRow.files.push(fileRow);
        }

        if (packageReferenceId) {
          const referenceRow = packageReferences.get(packageReferenceId);
          referenceRow.files.push(fileRow);
        }

        if (packageRevisionId) {
          const revisionRow = packageRevisions.get(packageRevisionId);
          revisionRow.files.push(fileRow);
        }

        rows.push(fileRow);
      });

      return rows;
    },
    sortConanFiles() {
      return [...this.packageFiles].sort((a, b) => {
        const aMeta = a.fileMetadata || {};
        const bMeta = b.fileMetadata || {};

        const aRecipeRevision = aMeta.recipeRevision || '';
        const bRecipeRevision = bMeta.recipeRevision || '';
        const recipeRevisionComparison = aRecipeRevision.localeCompare(bRecipeRevision);
        if (recipeRevisionComparison !== 0) return recipeRevisionComparison;

        const aPackageReference = aMeta.conanPackageReference || '';
        const bPackageReference = bMeta.conanPackageReference || '';
        const packageReferenceComparison = aPackageReference.localeCompare(bPackageReference);
        if (packageReferenceComparison !== 0) return packageReferenceComparison;

        const aPackageRevision = aMeta.packageRevision || '';
        const bPackageRevision = bMeta.packageRevision || '';
        const packageRevisionComparison = aPackageRevision.localeCompare(bPackageRevision);
        if (packageRevisionComparison !== 0) return packageRevisionComparison;

        return (a.fileName || '').localeCompare(b.fileName || '');
      });
    },
    getFileMetadataIds(file) {
      const metadata = file.fileMetadata || {};
      const recipeRevision =
        metadata.recipeRevision && metadata.recipeRevision !== '0' ? metadata.recipeRevision : null;
      const packageReference = metadata.conanPackageReference || null;
      const packageRevision =
        metadata.packageRevision && metadata.packageRevision !== '0'
          ? metadata.packageRevision
          : null;

      const recipeRevisionId = recipeRevision ? `recipe-${recipeRevision}` : null;
      const packageReferenceId = packageReference
        ? `reference-${recipeRevision || 'none'}-${packageReference}`
        : null;
      const packageRevisionId =
        packageRevision && packageReference
          ? `revision-${recipeRevision || 'none'}-${packageReference}-${packageRevision}`
          : null;

      return {
        recipeRevision,
        packageReference,
        packageRevision,
        recipeRevisionId,
        packageReferenceId,
        packageRevisionId,
      };
    },
    ensureGroupsExist({ file, rows, recipeRevisions, packageReferences, packageRevisions }) {
      const {
        recipeRevision,
        packageReference,
        packageRevision,
        recipeRevisionId,
        packageReferenceId,
        packageRevisionId,
      } = this.getFileMetadataIds(file);

      const addGroupIfNotExists = ({ id, fileName, badge, level, map }) => {
        if (!map.has(id)) {
          const row = { id, fileName, badge, level, isGroup: true, files: [] };
          map.set(id, row);
          rows.push(row);
        }
      };

      if (recipeRevision) {
        addGroupIfNotExists({
          id: recipeRevisionId,
          fileName: recipeRevision,
          badge: this.$options.i18n.recipeRevision,
          level: 0,
          map: recipeRevisions,
        });
      }

      if (packageReference) {
        addGroupIfNotExists({
          id: packageReferenceId,
          fileName: packageReference,
          badge: this.$options.i18n.packageReference,
          level: recipeRevision ? 1 : 0,
          map: packageReferences,
        });
      }

      if (packageRevision && packageReference) {
        addGroupIfNotExists({
          id: packageRevisionId,
          fileName: packageRevision,
          badge: this.$options.i18n.packageRevision,
          level: recipeRevision ? 2 : 1,
          map: packageRevisions,
        });
      }
    },
    createFileRow(file) {
      const { recipeRevision, packageReference, packageRevision } = this.getFileMetadataIds(file);

      return {
        ...file,
        size: this.formatSize(file.size),
        level: [recipeRevision, packageReference, packageRevision].filter((x) => x !== null).length,
        isFile: true,
      };
    },
    buildSimpleRows() {
      return this.packageFiles.map((file) => ({
        ...file,
        size: this.formatSize(file.size),
        showDetails: false,
        isFile: true,
        level: 0,
      }));
    },
    getRowAttributes(item) {
      return {
        'data-testid': item?.isGroup ? 'group-row' : 'file-row',
      };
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
    recipeRevision: s__('PackageRegistry|Recipe Revision'),
    packageReference: s__('PackageRegistry|Package Reference'),
    packageRevision: s__('PackageRegistry|Package Revision'),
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
      <gl-table
        ref="table"
        :busy="isLoading"
        :fields="filesTableHeaderFields"
        :items="tableRows"
        show-empty
        selectable
        select-mode="multi"
        selected-variant="primary"
        stacked="sm"
        :tbody-tr-attr="getRowAttributes"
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
            :checked="item.isGroup ? isGroupSelected(item) : rowSelected"
            :indeterminate="item.isGroup && isGroupIndeterminate(item)"
            class="gl-min-h-0"
            data-testid="package-files-checkbox"
            @change="
              item.isFile
                ? rowSelected
                  ? unselectRow()
                  : selectRow()
                : toggleGroupSelection(item, isGroupSelected(item))
            "
          />
        </template>

        <template #cell(name)="{ item, toggleDetails, detailsShowing }">
          <div
            :class="getIndentClass(item.level || 0)"
            class="gl-display-flex gl-align-items-center"
          >
            <template v-if="item.isGroup">
              <span class="gl-font-bold">{{ item.fileName }}</span>
              <gl-badge v-if="item.badge" size="sm" class="gl-ml-2" variant="info">{{
                item.badge
              }}</gl-badge>
              <span
                v-if="item.files.length"
                class="gl-font-sm gl-align-items-center gl-display-inline-flex gl-ml-2"
              >
                <gl-icon name="doc-compressed" class="gl-mr-1" />
                {{ item.files.length }}
              </span>
            </template>

            <template v-else>
              <gl-button
                v-if="hasDetails(item)"
                :icon="detailsShowing ? 'chevron-up' : 'chevron-down'"
                :aria-label="detailsShowing ? __('Collapse') : __('Expand')"
                data-testid="toggle-details-button"
                category="tertiary"
                class="!-gl-mt-2"
                size="small"
                @click="
                  toggleDetails();
                  trackToggleDetails(detailsShowing);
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

    <template v-if="$scopedSlots.upload" #footer>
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
