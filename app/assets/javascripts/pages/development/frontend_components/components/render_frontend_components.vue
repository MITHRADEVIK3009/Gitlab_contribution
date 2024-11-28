<script>
import {
  GlDisclosureDropdown,
  GlLoadingIcon,
  GlCollapsibleListbox,
  GlTooltip,
  GlForm,
  GlFormGroup,
  GlFormInput,
} from '@gitlab/ui'; // GitLab UI components
import { s__, sprintf } from '~/locale'; // Localization helpers
import mockProps from '../mock_props'; // Mock props data

export default {
  name: 'ComponentViewer',
  components: {
    GlDisclosureDropdown,
    GlLoadingIcon,
    GlCollapsibleListbox,
    GlTooltip,
    GlForm,
    GlFormGroup,
    GlFormInput,
  },
  data() {
    return {
      filePath: '', // Selected file path
      component: null, // Dynamically loaded component
      props: {}, // Props for the selected component
      errorMessage: null, // Error message, if any
      loading: false, // Loading state for the code viewer
      searchResults: Object.keys(mockProps), // Search results from the listbox
    };
  },
  methods: {
    async loadComponent() {
      if (!this.filePath) {
        this.errorMessage = s__('ErrorLog|Please select a file path.');
        return;
      }

      this.errorMessage = null;

      this.props = mockProps[this.filePath].props;

      try {
        this.loading = true;
        const allowedPaths = Object.keys(mockProps);
        if (allowedPaths.includes(this.filePath)) {
          const relativeFilePath = `../../../../../../../${this.filePath}`;
          /* eslint-disable import/no-dynamic-require */
          this.component = (await import(relativeFilePath)).default;
        }
      } catch (error) {
        this.errorMessage = sprintf(s__('ErrorLog|Failed to load component %{filePath}'), {
          filePath: this.filePath,
        });
      } finally {
        this.loading = false;
      }
    },
    handleSearch(query) {
      this.searchResults = Object.keys(mockProps).filter((key) =>
        key.toLowerCase().includes(query.toLowerCase()),
      );
    },
    updateProp(key, value) {
      if (typeof this.props[key] === 'number') {
        this.props = { ...this.props, [key]: Number(value) };
      } else if (typeof this.props[key] === 'boolean') {
        this.props = { ...this.props, [key]: value === 'true' };
      } else {
        this.props = { ...this.props, [key]: value };
      }
    },
    formatSearchResult(searchResults) {
      return searchResults.map((path) => ({ text: path, value: path }));
    },
  },
};
</script>

<template>
  <div class="gl-flex gl-h-screen gl-flex-col">
    <!-- Input Field and Dropdown -->
    <div class="gl-border-b gl-flex gl-flex-col gl-border-gray-300 gl-p-4">
      <label for="file-path-input" class="gl-mb-2 gl-font-bold">
        {{ s__('Titles|Component Path') }}
        <gl-tooltip target="file-path-input" class="gl-ml-2">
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
        class="gl-mb-4"
        start-opened
        @search="handleSearch"
        @select="loadComponent"
      />
    </div>

    <!-- Panels (Visible only when a component is selected) -->
    <div v-if="filePath" class="gl-flex gl-flex-1">
      <!-- Middle Panel: Component Renderer -->
      <div class="gl-border-r gl-w-1/3 gl-border-gray-300 gl-p-4">
        <h3 class="gl-mb-4 gl-font-bold">{{ s__('Titles|Rendered Component') }}</h3>
        <div v-if="errorMessage" class="gl-font-bold gl-text-red-500">
          {{ errorMessage }}
        </div>
        <div v-else-if="component">
          <component :is="component" v-bind="props" />
        </div>
        <div v-else class="gl-text-gray-500">
          {{ s__('Messages|Select a component to render it') }}
        </div>
      </div>

      <!-- Right Panel: Props & Internal State -->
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
              :value="JSON.stringify(value)"
              :type="typeof value === 'boolean' ? 'checkbox' : 'text'"
              class="gl-rounded gl-w-full gl-border-gray-300"
              @input="updateProp(key, JSON.parse($event.target.value))"
            />
          </gl-form-group>
        </gl-form>
      </div>
    </div>
  </div>
</template>
