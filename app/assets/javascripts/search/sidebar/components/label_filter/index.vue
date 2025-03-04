<script>
import {
  GlSearchBoxByType,
  GlLabel,
  GlLoadingIcon,
  GlDropdownDivider,
  GlDropdownSectionHeader,
  GlFormCheckboxGroup,
  GlDropdownForm,
  GlAlert,
  GlCollapsibleListbox,
  GlOutsideDirective as Outside,
} from '@gitlab/ui';
// eslint-disable-next-line no-restricted-imports
import { mapActions, mapState, mapGetters } from 'vuex';
import { difference, uniq } from 'lodash';
import { rgbFromHex } from '@gitlab/ui/dist/utils/utils';
import { slugify } from '~/lib/utils/text_utility';

import DropdownKeyboardNavigation from '~/vue_shared/components/dropdown_keyboard_navigation.vue';

import { I18N } from '~/vue_shared/global_search/constants';
import {
  FIRST_DROPDOWN_INDEX,
  SEARCH_BOX_INDEX,
  SEARCH_INPUT_DESCRIPTION,
  SEARCH_RESULTS_DESCRIPTION,
  LABEL_FILTER_HEADER,
  LABEL_FILTER_PARAM,
} from '../../constants';
import LabelDropdownItems from './label_dropdown_items.vue';

import { trackSelectCheckbox, trackOpenDropdown } from './tracking';
import { error } from 'ajv/dist/vocabularies/applicator/dependencies';

export default {
  name: 'LabelFilter',
  directives: { Outside },
  components: {
    DropdownKeyboardNavigation,
    GlSearchBoxByType,
    LabelDropdownItems,
    GlLabel,
    GlDropdownDivider,
    GlDropdownSectionHeader,
    GlFormCheckboxGroup,
    GlDropdownForm,
    GlLoadingIcon,
    GlAlert,
    GlCollapsibleListbox,
  },
  data() {
    return {
      currentFocusIndex: SEARCH_BOX_INDEX,
      isFocused: false,
      combinedSelectedLabels: [],
      dropdownSelectedLabels: [],
    };
  },
  i18n: I18N,
  computed: {
    ...mapState(['searchLabelString', 'query', 'urlQuery', 'aggregations']),
    ...mapGetters([
      'filteredLabels',
      'labelAggregationBuckets',
      'filteredUnselectedLabels',
      'filteredAppliedSelectedLabels',
      'appliedSelectedLabels',
      'unselectedLabels',
      'unappliedNewLabels',
    ]),
    currentFocusedOption() {
      return this.filteredLabels[this.currentFocusIndex] || null;
    },
    currentFocusedId() {
      return `${slugify(this.currentFocusedOption?.parent_full_name || 'undefined-name')}_${slugify(
        this.currentFocusedOption?.title || 'undefined-title',
      )}`;
    },
    hasSelectedLabels() {
      return this.filteredAppliedSelectedLabels?.length > 0;
    },
    hasUnselectedLabels() {
      return this.filteredUnselectedLabels?.length > 0;
    },
    labelSearchBox() {
      return this.$refs.searchLabelInputBox?.$el.querySelector('[role=searchbox]');
    },
    combinedSelectedFilters() {
      const appliedSelectedLabelKeys = this.appliedSelectedLabels.map((label) => label.title);
      const { labels = [] } = this.query;

      const uniqueResults = uniq([...appliedSelectedLabelKeys, ...labels]);

      return uniqueResults;
    },
    searchLabels: {
      get() {
        return this.searchLabelString;
      },
      set(value) {
        this.setLabelFilterSearch({ value });
      },
    },

    items() {
      return this.filteredUnselectedLabels.map((item) => ({ ...item, value: item.title }));
    },
  },
  watch: {
    combinedSelectedFilters(newLabels, oldLabels) {
      const hasDifference = difference(newLabels, oldLabels).length > 0;
      if (hasDifference) {
        this.combinedSelectedLabels = newLabels;
      }
    },
    filteredAppliedSelectedLabels(newCount, oldCount) {
      if (newCount.length !== oldCount.length) {
        this.currentFocusIndex = FIRST_DROPDOWN_INDEX;
      }
    },
  },
  async created() {
    await this.fetchAllAggregation();
  },
  methods: {
    ...mapActions(['fetchAllAggregation', 'setQuery', 'closeLabel', 'setLabelFilterSearch']),
    async onOpen() {
      trackOpenDropdown();
    },

    onLabelClose(event) {
      if (!event?.target?.closest('.gl-label')?.dataset) {
        return;
      }

      const { title } = event.target.closest('.gl-label').dataset;
      this.closeLabel({ title });
    },
    inactiveLabelColor(label) {
      return `rgba(${rgbFromHex(label.color)}, 0.3)`;
    },
    getLabelNameById(labelIds) {
      const labelNames = labelIds.map((id) => {
        const label = this.labelAggregationBuckets.find((filteredLabel) => {
          return filteredLabel.key === String(id);
        });
        return label?.title;
      });
      return labelNames;
    },
    convertLabelNamesToIds(labelNames) {
      const labels = labelNames.map((labelName) =>
        this.labelAggregationBuckets.find((label) => {
          return label.title === labelName;
        }),
      );
      return labels.map((label) => label.key);
    },
    onSearch(query) {
      this.searchQuery = query;
    },
    onSelect(value) {
      this.setQuery({ key: this.$options.LABEL_FILTER_PARAM, value });
    },
  },
  FIRST_DROPDOWN_INDEX,
  SEARCH_RESULTS_DESCRIPTION,
  SEARCH_INPUT_DESCRIPTION,
  LABEL_FILTER_PARAM,
  LABEL_FILTER_HEADER,
};
</script>

<template>
  <div class="label-filter gl-relative gl-pb-0 md:gl-pt-0">
    <div class="gl-mb-2 gl-text-sm gl-font-bold" data-testid="label-filter-title">
      {{ $options.LABEL_FILTER_HEADER }}
    </div>
    <div>
      <gl-label
        v-for="label in unappliedNewLabels"
        :key="label.key"
        class="gl-mb-2 gl-mr-2 gl-bg-subtle"
        :data-key="label.key"
        :background-color="inactiveLabelColor(label)"
        :title="label.title"
        :show-close-button="false"
        data-testid="unapplied-label"
      />
      <gl-label
        v-for="label in unselectedLabels"
        :key="label.key"
        class="gl-mb-2 gl-mr-2 gl-bg-subtle"
        :data-key="label.key"
        :background-color="inactiveLabelColor(label)"
        :title="label.title"
        :show-close-button="false"
        data-testid="unselected-label"
      />
      <gl-label
        v-for="label in appliedSelectedLabels"
        :key="label.title"
        class="gl-mb-2 gl-mr-2 gl-bg-subtle"
        :data-title="label.title"
        :background-color="label.color"
        :title="label.title"
        :show-close-button="true"
        data-testid="label"
        @close="onLabelClose"
      />
    </div>
    <span :id="$options.SEARCH_INPUT_DESCRIPTION" role="region" class="gl-sr-only">{{
      $options.i18n.DESCRIBE_LABEL_FILTER_INPUT
    }}</span>
    <gl-collapsible-listbox
      ref="listbox"
      v-model="dropdownSelectedLabels"
      multiple
      block
      searchable
      :header-text="$options.i18n.DROPDOWN_HEADER"
      :toggle-text="$options.i18n.SEARCH_LABELS"
      :loading="aggregations.loading"
      :no-results-text="$options.i18n.NO_LABELS_FOUND"
      :searching="aggregations.fetching"
      :items="items"
      :error="$options.i18n.AGGREGATIONS_ERROR_MESSAGE"
      @open="onOpen"
      @search="onSearch"
      @select="onSelect"
    >
      <template #list-item="{ item }">
        <span
          data-testid="label-color-indicator"
          class="gl-mr-3 gl-inline-block gl-h-5 gl-min-w-5 gl-rounded-base gl-align-bottom"
          :style="{ 'background-color': item.color }"
        ></span>
        <span class="label-title gl-m-0 gl-break-all gl-p-0 gl-text-align-inherit">{{
          item.title
        }}</span>
      </template>
    </gl-collapsible-listbox>
  </div>
</template>
