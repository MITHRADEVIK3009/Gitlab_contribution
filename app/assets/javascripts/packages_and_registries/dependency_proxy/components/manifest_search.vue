<script>
import { GlSearchBoxByType, GlSorting, GlSortingItem } from '@gitlab/ui';
import { __ } from '~/locale';

export default {
  name: 'ManifestSearchAndSort',
  components: {
    GlSearchBoxByType,
    GlSorting,
    GlSortingItem,
  },
  i18n: {
    searchPlaceholder: __('Filter results'),
    cached: __('Cached'),
    version: __('Version'),
    name: __('Name'),
  },
  props: {
    sort: {
      type: String,
      required: true,
    },
    fileName: {
      type: String,
      required: true,
    },
  },
  emits: ['search', 'sort'],
  data() {
    return {
      sortProperties: {
        NAME_ASC: {
          text: this.$options.i18n.name,
          isAscending: true,
        },
        NAME_DESC: {
          text: this.$options.i18n.name,
          isAscending: false,
        },
        CREATED_ASC: {
          text: this.$options.i18n.cached,
          isAscending: true,
        },
        CREATED_DESC: {
          text: this.$options.i18n.cached,
          isAscending: false,
        },
        VERSION_ASC: {
          text: this.$options.i18n.version,
          isAscending: true,
        },
        VERSION_DESC: {
          text: this.$options.i18n.version,
          isAscending: false,
        },
      },
      debounceTime: 500,
    };
  },
  computed: {
    isAscending() {
      return this.sortProperties[this.sort].isAscending;
    },
    dropdownText() {
      return this.sortProperties[this.sort].text;
    },
    sortType() {
      return this.sort.split('_')[0];
    },
  },
  methods: {
    onSortItemClick(key) {
      this.sortMyData(key, this.isAscending);
    },
    onDirectionChange(isAscending) {
      this.sortMyData(this.sortType, isAscending);
    },
    sortMyData(sortBy, isAscending) {
      this.$emit('sort', `${sortBy}_${isAscending ? 'ASC' : 'DESC'}`);
    },
    isActive(key) {
      return this.sortType === key;
    },
  },
};
</script>

<template>
  <div class="gl-display-flex gl-p-5 gl-bg-gray-10 gl-border-solid gl-border-1 gl-border-gray-100">
    <gl-search-box-by-type
      :value="fileName"
      :placeholder="$options.i18n.searchPlaceholder"
      :debounce="debounceTime"
      class="gl-mr-4 gl-flex-grow-1"
      data-testid="manifest-search-box"
      @input="$emit('search', $event)"
    />
    <gl-sorting
      :text="dropdownText"
      :is-ascending="isAscending"
      data-testid="manifest-sort-direction"
      @sortDirectionChange="onDirectionChange"
    >
      <gl-sorting-item
        data-testid="created-sort-item"
        :active="isActive('CREATED')"
        @click="onSortItemClick('CREATED')"
        >{{ $options.i18n.cached }}</gl-sorting-item
      >
      <gl-sorting-item
        data-testid="version-sort-item"
        :active="isActive('VERSION')"
        @click="onSortItemClick('VERSION')"
        >{{ $options.i18n.version }}</gl-sorting-item
      >
      <gl-sorting-item
        data-testid="name-sort-item"
        :active="isActive('NAME')"
        @click="onSortItemClick('NAME')"
        >{{ $options.i18n.name }}</gl-sorting-item
      >
    </gl-sorting>
  </div>
</template>
