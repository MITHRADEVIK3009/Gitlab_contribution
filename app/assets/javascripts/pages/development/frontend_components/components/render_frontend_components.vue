<script>
import { GlCollapsibleListbox, GlTooltip, GlForm, GlFormGroup, GlFormInput } from '@gitlab/ui';
import { s__ } from '~/locale';
import mockProps from '../mock_props';
import ComponentRenderer from './component_renderer.vue';

export default {
  name: 'ComponentViewer',
  components: {
    GlCollapsibleListbox,
    GlTooltip,
    GlForm,
    GlFormGroup,
    GlFormInput,
    ComponentRenderer,
  },
  data() {
    return {
      filePath: '',
      props: {},
      errorMessage: null,
      loading: false,
      searchResults: Object.keys(mockProps),
    };
  },
  methods: {
    async loadComponent() {
      if (!this.filePath) {
        this.errorMessage = s__('ErrorLog|Please select a file path.');
        return;
      }

      this.errorMessage = null;

      const mock = mockProps[this.filePath];
      if (mock && mock.props) {
        this.props = { ...mock.props };
      } else {
        this.props = {};
        this.errorMessage = s__('ErrorLog|No props found for the selected component.');
      }
    },
    handleSearch(query) {
      this.searchResults = Object.keys(mockProps).filter((key) =>
        key.toLowerCase().includes(query.toLowerCase()),
      );
    },
    updateProp(key, updateValue) {
      const oldValue = this.props[key];
      let tempValue;

      // Handle arrays separately
      if (Array.isArray(oldValue)) {
        try {
          tempValue = JSON.parse(updateValue); // Attempt to parse string into an array
          if (!Array.isArray(tempValue))
            throw new Error(s__('ErrorLog|Invalid array format. Use JSON syntax.'));
        } catch (e) {
          this.errorMessage = e;
          return;
        }
      } else if (typeof oldValue === 'number') {
        tempValue = Number(updateValue);
      } else if (typeof oldValue === 'boolean') {
        tempValue = typeof updateValue === 'boolean' ? updateValue : updateValue === 'true';
      }
      this.props = { ...this.props, [key]: tempValue };
    },
    formatSearchResult(searchResults) {
      return searchResults.map((path) => ({ text: path, value: path }));
    },
    getInputType(value) {
      if (typeof value === 'boolean') return 'checkbox';
      if (typeof value === 'number') return 'number';
      if (Array.isArray(value)) return 'text'; // Serialize arrays as JSON strings for editing
      return 'text'; // Default type for strings or other types
    },
  },
};
</script>

<template>
  <div class="gl-flex gl-h-screen gl-flex-col">
    <div class="gl-border-b gl-flex gl-flex-col gl-border-gray-300 gl-p-4">
      <label id="file-path-input-label" for="file-path-input" class="gl-mb-2 gl-font-bold">
        {{ s__('Titles|Component Path') }}
        <gl-tooltip target="file-path-input-label" class="gl-ml-2">
          {{ s__('Tooltips|Enter the full or partial file path of your component.') }}
        </gl-tooltip>
      </label>
      <gl-collapsible-listbox
        v-model="filePath"
        :items="formatSearchResult(searchResults)"
        :searchable="true"
        search-placeholder="Search for a file path..."
        header-text="Available Components"
        reset-button-label="Clear Selection"
        class="gl-mb-4 gl-w-full"
        start-opened
        @search="handleSearch"
        @select="loadComponent"
      />
    </div>

    <div v-if="filePath" class="gl-flex gl-flex-1">
      <component-renderer
        class="gl-border-r gl-w-1/3 gl-border-gray-300 gl-p-4"
        :file-path="filePath"
        :props="props"
      />

      <div class="gl-w-1/3 gl-p-4">
        <h3 class="gl-mb-4 gl-font-bold">{{ s__('Titles|Props & Internal State') }}</h3>
        <gl-form>
          <gl-form-group
            v-for="(value, key) in props"
            :key="key"
            :label="key"
            :label-for="`input-${key}`"
          >
            <gl-form-input
              :id="`input-${key}`"
              v-model="props[key]"
              :type="getInputType(value)"
              class="gl-rounded gl-w-full gl-border-gray-300"
            />
          </gl-form-group>
        </gl-form>
      </div>
    </div>
  </div>
</template>
