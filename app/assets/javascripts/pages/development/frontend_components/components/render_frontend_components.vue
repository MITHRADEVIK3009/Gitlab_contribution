<script>
import { GlDisclosureDropdown, GlLoadingIcon, GlCollapsibleListbox, GlTooltip } from '@gitlab/ui'; // GitLab UI components
import { s__, sprintf } from '~/locale'; // Localization helpers
import BlobContent from '../../../../blob/components/blob_content.vue'; // Error handling component
import mockProps from '../mock_props'; // Mock props data

export default {
  name: 'ComponentViewer',
  components: {
    GlDisclosureDropdown,
    GlLoadingIcon,
    GlCollapsibleListbox,
    GlTooltip,
    BlobContent,
  },
  data() {
    return {
      filePath: '', // Selected file path
      component: null, // Dynamically loaded component
      props: {}, // Props for the selected component
      internalState: {}, // Placeholder for component's internal state
      errorMessage: null, // Error message, if any
      content: '', // Content for the code viewer
      loading: false, // Loading state for the code viewer
      activeViewer: {
        type: 'rich', // Viewer type: 'rich' or 'simple'
        renderError: null, // Error state for the viewer
      },
      searchResults: Object.keys(mockProps), // Search results from the listbox
    };
  },
  computed: {
    codePath() {
      return `../../../../../../../${this.filePath}`;
    },
  },
  methods: {
    async loadComponent() {
      if (!this.filePath) {
        this.errorMessage = s__('ErrorLog|Please select a file path.');
        return;
      }

      this.errorMessage = null;

      const mock = mockProps[this.filePath];
      if (!mock) {
        this.component = null;
        this.props = {};
        this.errorMessage = sprintf(s__('ErrorLog|No mock props found for %{filePath}'), {
          filePath: this.filePath,
        });
        return;
      }

      try {
        this.loading = true;
        const allowedPaths = Object.keys(mockProps);
        if (allowedPaths.includes(this.filePath)) {
          const relativeFilePath = `../../../../../../../${this.filePath}`;
          /* eslint-disable import/no-dynamic-require */
          this.component = (await import(relativeFilePath)).default;
        }
        this.props = { ...mock.props };
        this.content = `// Code content loaded from: ${this.codePath}`;
        this.activeViewer.renderError = null;
      } catch (error) {
        this.component = null;
        this.props = {};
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
      this.props[key] = value;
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
        @search="handleSearch"
        @select="loadComponent"
      />
    </div>

    <!-- Panels (Visible only when a component is selected) -->
    <div v-if="filePath" class="gl-flex gl-flex-1">
      <blob-content
        :blob="blobData"
        :content="content"
        :active-viewer="activeViewer"
        :loading="loading"
      />
    </div>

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
      <table class="gl-border gl-w-full gl-border-gray-300">
        <thead>
          <tr class="gl-bg-gray-100">
            <th class="gl-p-2">{{ s__('TableHeaders|Prop') }}</th>
            <th class="gl-p-2">{{ s__('TableHeaders|Value') }}</th>
          </tr>
        </thead>
        <tbody>
          <tr v-for="(value, key) in props" :key="key" class="gl-border-t gl-border-gray-300">
            <td class="gl-p-2">{{ key }}</td>
            <td class="gl-p-2">
              <input
                type="text"
                class="gl-rounded gl-border gl-w-full gl-border-gray-300"
                :value="value"
                @input="updateProp(key, $event.target.value)"
              />
            </td>
          </tr>
        </tbody>
      </table>
    </div>
  </div>
</template>
