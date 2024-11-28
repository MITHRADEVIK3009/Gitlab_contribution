<script>
import { GlCollapsibleListbox, GlTooltip, GlForm, GlFormGroup, GlFormInput } from '@gitlab/ui'; // GitLab UI components
import { s__ } from '~/locale'; // Localization helpers
import mockProps from '../mock_props'; // Mock props data
import ComponentRenderer from './component_renderer.vue'; // New component for rendering the selected component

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
    // const currentFilePath =
    //   'app/assets/javascripts/pages/development/frontend_components/components/component_renderer.vue';

    // // Helper function to compute relative import path
    // function getRelativeImportPath(currentPath, targetPath) {
    //   const currentParts = currentPath.split('/').slice(0, -1); // Exclude the current file name
    //   const targetParts = targetPath.split('/');

    //   // Find common path prefix
    //   let i = 0;
    //   while (
    //     currentParts[i] === targetParts[i] &&
    //     i < currentParts.length &&
    //     i < targetParts.length
    //   ) {
    //     i++;
    //   }

    //   // Calculate relative path
    //   const upLevels = currentParts.length - i; // Levels to go up
    //   const downPath = targetParts.slice(i).join('/'); // Path to go down
    //   return `${'../'.repeat(upLevels)}${downPath}`;
    // }

    // // Process mockProps to generate the allComponentImports object
    // const allComponentImports = Object.keys(mockProps)
    //   .map((componentName) => {
    //     // Extract the parent folder and file name without extension
    //     const parts = componentName.split('/');
    //     const parentFolder = parts[parts.length - 2];
    //     const fileName = parts[parts.length - 1].replace('.vue', ''); // Remove .vue extension
    //     const stringKey = `${parentFolder}__${fileName}`; // Key format

    //     // Determine relative import path
    //     const relativePath = getRelativeImportPath(currentFilePath, componentName);

    //     // Return the key-value pair for import
    //     return `${stringKey}: () => import('${relativePath}'),`;
    //   })
    //   .join('\n');

    return {
      // allComponentImports,
      filePath: '', // Selected file path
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
      <component-renderer
        class="gl-border-r gl-w-1/3 gl-border-gray-300 gl-p-4"
        :file-path="filePath"
        :props="props"
      />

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
    <p>
      <!-- {{ allComponentImports }} -->
    </p>
  </div>
</template>
