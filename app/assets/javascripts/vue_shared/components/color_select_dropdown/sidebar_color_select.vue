<script>
import { createAlert } from '~/alert';
import { s__ } from '~/locale';
import SidebarEditableItem from '~/sidebar/components/sidebar_editable_item.vue';
import { DEFAULT_COLOR, COLOR_WIDGET_COLOR } from './constants';
import ColorSelectDropdown from './color_select_dropdown.vue';
import DropdownValue from './dropdown_value.vue';
import epicColorQuery from './graphql/epic_color.query.graphql';
import updateEpicColorMutation from './graphql/epic_update_color.mutation.graphql';

export default {
  i18n: {
    assignColor: s__('ColorWidget|Assign epic color'),
    dropdownButtonText: COLOR_WIDGET_COLOR,
    fetchingError: s__('ColorWidget|Error fetching epic color.'),
    updatingError: s__('ColorWidget|An error occurred while updating color.'),
    widgetTitle: COLOR_WIDGET_COLOR,
  },
  components: {
    DropdownValue,
    ColorSelectDropdown,
    SidebarEditableItem,
  },
  props: {
    allowEdit: {
      type: Boolean,
      required: false,
      default: false,
    },
    iid: {
      type: String,
      required: false,
      default: '',
    },
    fullPath: {
      type: String,
      required: true,
    },
    dropdownButtonText: {
      type: String,
      required: false,
      default: COLOR_WIDGET_COLOR,
    },
    dropdownTitle: {
      type: String,
      required: false,
      default: s__('ColorWidget|Assign epic color'),
    },
  },
  data() {
    return {
      issuableColor: null,
      colorUpdateInProgress: false,
      oldIid: null,
      sidebarExpandedOnClick: false,
      selectedColor: DEFAULT_COLOR.value,
    };
  },
  apollo: {
    selectedColor: {
      query: epicColorQuery,
      variables() {
        return {
          iid: this.iid,
          fullPath: this.fullPath,
        };
      },
      update(data) {
        return data.workspace?.issuable?.color || DEFAULT_COLOR.value;
      },
      error() {
        createAlert({
          message: this.$options.i18n.fetchingError,
          captureError: true,
        });
      },
    },
  },
  computed: {
    isLoading() {
      return this.colorUpdateInProgress || this.$apollo.queries.selectedColor.loading;
    },
  },
  watch: {
    iid(_, oldVal) {
      this.oldIid = oldVal;
    },
  },
  methods: {
    setColor(color) {
      this.updateSelectedColor(color);
      this.collapseEditableItem();
    },
    collapseEditableItem() {
      this.$refs.editable?.collapse();
      if (this.sidebarExpandedOnClick) {
        this.sidebarExpandedOnClick = false;
        this.$emit('toggleCollapse');
      }
    },
    getUpdateVariables(color) {
      const currentIid = this.oldIid || this.iid;

      return {
        iid: currentIid,
        groupPath: this.fullPath,
        color,
      };
    },
    updateSelectedColor(color) {
      this.colorUpdateInProgress = true;

      const input = this.getUpdateVariables(color);

      this.$apollo
        .mutate({
          mutation: updateEpicColorMutation,
          variables: { input },
        })
        .then(({ data }) => {
          if (data.updateIssuableColor?.errors?.length) {
            throw new Error();
          }
        })
        .catch((error) =>
          createAlert({
            message: this.$options.i18n.updatingError,
            captureError: true,
            error,
          }),
        )
        .finally(() => {
          this.colorUpdateInProgress = false;
        });
    },
  },
};
</script>

<template>
  <div class="labels-select-wrapper gl-relative">
    <sidebar-editable-item
      ref="editable"
      :title="$options.i18n.widgetTitle"
      :loading="isLoading"
      :can-edit="allowEdit"
      @open="oldIid = null"
    >
      <template #collapsed>
        <dropdown-value :selected-color="selectedColor">
          <slot></slot>
        </dropdown-value>
      </template>
      <template #default="{ edit }">
        <dropdown-value :selected-color="selectedColor" class="gl-mb-2">
          <slot></slot>
        </dropdown-value>
        <color-select-dropdown
          v-if="edit"
          :selected-color="selectedColor"
          :start-opened="true"
          @closeDropdown="collapseEditableItem"
          @updateSelectedColor="setColor"
        />
      </template>
    </sidebar-editable-item>
  </div>
</template>
