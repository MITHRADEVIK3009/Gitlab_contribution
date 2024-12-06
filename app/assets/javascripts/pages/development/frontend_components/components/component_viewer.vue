<script>
import { GlCollapsibleListbox, GlTooltip, GlLoadingIcon, GlAlert } from '@gitlab/ui';
import { s__ } from '~/locale';
import componentTestData from '../data/component_test_data.json';
import styleData from '../data/style_data.json';
import ComponentRenderer from './component_renderer.vue';
import MockPropsEditor from './mock_props_editor.vue';

export default {
  name: 'ComponentViewer',
  components: {
    GlCollapsibleListbox,
    GlTooltip,
    GlLoadingIcon,
    GlAlert,
    ComponentRenderer,
    MockPropsEditor,
  },
  data() {
    return {
      filePath: '',
      selectedUrl: '',
      errorMessage: null,
      loading: false,
      searchResults: Object.keys(componentTestData),
      props: {},
      mockProvide: {},
      rendererKey: 0, // Used to force re-render of the ComponentRenderer
      urlsForComponent: [],
      selectedStyles: [],
      inlineStyles: [],
    };
  },
  computed: {
    propsForRendering() {
      return this.props; // Pass the props as they are
    },
    listboxItems() {
      return this.searchResults.map((path) => ({ text: path, value: path }));
    },
    urlListboxItems() {
      // Map URLs with unique keys (e.g., combining index and URL)
      return this.urlsForComponent.map((url, index) => ({
        text: url, // Display URL
        value: url, // The actual value
        key: `${url}-${index}`, // Unique key for Vue
      }));
    },
  },
  watch: {
    filePath: {
      immediate: true,
      async handler(newFilePath) {
        this.loading = true;
        await this.syncMockData(newFilePath);
        this.loading = false;
        this.updateURLState();
      },
    },
    selectedUrl: {
      immediate: true,
      handler(newUrl) {
        this.syncPropsAndProvide(newUrl); // Sync props and provide when URL changes
        this.syncStyles(newUrl); // Sync styles when URL changes
      },
    },
  },
  created() {
    this.loadFromURL();
  },
  methods: {
    async syncMockData(newFilePath) {
      if (!newFilePath) {
        this.resetMockData();
        this.errorMessage = s__('Debug|Please select a file path.');
        return;
      }

      this.errorMessage = null;

      try {
        const componentMockDataOptions = componentTestData[newFilePath];
        if (!componentMockDataOptions) {
          this.resetMockData();
          this.errorMessage = s__('Debug|Component data not found.');
          return;
        }

        // Extract all URLs for the component
        this.urlsForComponent = componentMockDataOptions.flatMap(
          (entry) => entry.urlsWithThisData || [],
        );
        this.urlsForComponent = [...new Set(this.urlsForComponent)];

        // Reset selectedUrl to the first URL in the new component data
        this.selectedUrl = this.urlsForComponent[0] || '';

        if (!this.selectedUrl) {
          this.resetMockData();
          this.errorMessage = s__('Debug|No URLs available for the selected component.');
          return;
        }

        // Sync props and styles for the first URL
        const mockData = componentMockDataOptions.find((entry) =>
          entry.urlsWithThisData?.includes(this.selectedUrl),
        );

        if (mockData) {
          this.mockProvide = mockData.provide || {};
          this.props = { ...mockData.props };
          this.syncStyles(this.selectedUrl); // Sync styles for the selected URL
          this.reloadComponent(); // Re-render the component with updated props
        } else {
          this.resetMockData();
          this.errorMessage = s__('Debug|No matching data found for the selected URL.');
        }
      } catch (error) {
        console.error(error);
        this.errorMessage = s__('Debug|Failed to load mock data.');
      }
    },
    syncStyles(url) {
      const styles = styleData[url] || { stylesheets: [], inlineStyles: [] };
      this.selectedStyles = styles.stylesheets;
      this.inlineStyles = styles.inlineStyles;
      this.injectStyles();
    },
    resetMockData() {
      this.props = {};
      this.mockProvide = {};
      this.urlsForComponent = [];
      this.selectedStyles = [];
      this.inlineStyles = [];
    },
    injectStyles() {
      // Remove previously injected styles
      document.querySelectorAll('[data-injected-style]').forEach((node) => node.remove());

      // Add stylesheets
      this.selectedStyles.forEach((stylesheet) => {
        const link = document.createElement('link');
        link.rel = 'stylesheet';
        link.href = stylesheet.href;
        link.type = stylesheet.type || 'text/css';
        link.media = stylesheet.media || 'all';
        link.dataset.injectedStyle = 'true';
        document.head.appendChild(link);
      });

      // Add inline styles
      this.inlineStyles.forEach((style) => {
        const styleNode = document.createElement('style');
        styleNode.type = style.type || 'text/css';
        styleNode.textContent = style.content;
        styleNode.dataset.injectedStyle = 'true';
        document.head.appendChild(styleNode);
      });
    },
    handleSearch(query) {
      this.searchResults = Object.keys(componentTestData).filter((key) =>
        key.toLowerCase().includes(query.toLowerCase()),
      );
    },
    reloadComponent() {
      this.rendererKey += 1; // Increment the key to force re-render
    },
    updateURLState() {
      const params = new URLSearchParams();

      if (this.filePath) params.set('filePath', this.filePath);
      if (this.selectedUrl) params.set('url', this.selectedUrl);

      const newURL = `${window.location.pathname}?${params.toString()}`;
      window.history.pushState({}, '', newURL);
    },
    loadFromURL() {
      const params = new URLSearchParams(window.location.search);

      if (params.has('filePath')) {
        this.filePath = params.get('filePath');
      }

      if (params.has('url')) {
        this.selectedUrl = params.get('url');
      }
    },
    handleRendererError(message) {
      this.errorMessage = message;
    },
    handlePropsUpdate(updatedProps) {
      this.props = { ...updatedProps }; // Update props with new values
      this.reloadComponent(); // Force re-render
    },
    handleProvideUpdate(updatedProvide) {
      this.mockProvide = { ...updatedProvide }; // Update provide with new values
      this.reloadComponent(); // Force re-render
    },
    handleReloadProvide() {
      this.reloadComponent();
    },
  },
};
</script>

<template>
  <div class="gl-flex gl-h-screen gl-flex-col">
    <!-- Existing Content -->
    <div class="gl-flex gl-flex-col gl-p-6">
      <h1 class="gl-mb-2 gl-text-heading">
        {{ s__('Debug|Component Viewer') }}
      </h1>
      <p class="gl-text-subtle">
        {{
          s__(
            'Debug|This page allows you to select and preview Vue components, edit their mock props, and see how they behave in real time.',
          )
        }}
      </p>
    </div>

    <!-- Warnings Section -->
    <div class="gl-border gl-flex gl-flex-col gl-border-orange-700 gl-bg-orange-50 gl-p-6">
      <h4 class="gl-mb-2 gl-font-bold gl-text-warning">
        {{ s__('Debug|Important Warnings') }}
      </h4>
      <ul class="gl-list-disc gl-pl-6">
        <li>
          {{
            s__(
              'Debug|Only works on some components. A fraction of the total components are available to render currently.',
            )
          }}
        </li>
        <li>
          {{
            s__(
              'Debug|Components with provide/inject are not working due to lack of data but as a proof of concept, this component does work: app/assets/javascripts/vue_shared/new_namespace/new_namespace_page.vue',
            )
          }}
        </li>
        <li>
          {{
            s__(
              'Debug|The page SCSS is not loaded onto this page, do not use for validating visual changes (yet).',
            )
          }}
        </li>
        <li>
          {{
            s__('Debug|This entire page is untested and not for release; it is a prototype only.')
          }}
        </li>
      </ul>
    </div>

    <!-- File Path Selector Section -->
    <div class="gl-border-b gl-flex gl-flex-col gl-border-brand-purple-01g gl-p-6">
      <h4 class="gl-mb-2 gl-text-strong">
        {{ s__('Debug|Select a Component') }}
      </h4>
      <p class="gl-text-subtle">
        {{
          s__(
            'Debug|Use this section to select a Vue component by its file path. The dropdown is searchable, making it easy to locate the component you need. This is particularly helpful when debugging or iterating on specific components.',
          )
        }}
      </p>
      <label id="file-path-input-label" for="file-path-input" class="gl-mb-2 gl-text-default">
        {{ s__('Debug|Component Path') }}
        <gl-tooltip target="file-path-input-label" class="gl-ml-2">
          {{ s__('Debug|Enter the full or partial file path of your component.') }}
        </gl-tooltip>
      </label>
      <gl-collapsible-listbox
        v-model="filePath"
        :items="listboxItems"
        :searchable="true"
        :search-placeholder="s__('Debug|Type to find a component (e.g., header.vue)')"
        :header-text="s__('Debug|Available Components')"
        :reset-button-label="s__('Debug|Clear Selection')"
        class="gl-mb-4 gl-w-full"
        fluid-width
        @search="handleSearch"
      />
    </div>

    <!-- URL Selector -->
    <div v-if="urlsForComponent.length" class="gl-border-b gl-p-6">
      <h4 class="gl-mb-2 gl-text-strong">{{ s__('Debug|Select a URL') }}</h4>
      <gl-collapsible-listbox
        key="url-listbox"
        v-model="selectedUrl"
        :items="urlListboxItems"
        :header-text="s__('Debug|Available URLs')"
        fluid-width
      />
      <!-- Added note about default URL selection -->
      <p class="gl-mt-2 gl-text-subtle">
        {{ s__('Debug|By default, the first available URL is automatically selected.') }}
      </p>
    </div>

    <!-- Error Alert -->
    <gl-alert v-if="errorMessage" :dismissible="true" variant="danger">
      {{ errorMessage }}
    </gl-alert>

    <!-- Rendered Component -->
    <div v-if="filePath" class="gl-flex gl-flex-1">
      <!-- Component Renderer Section -->
      <div class="gl-border-r gl-w-1/3 gl-border-brand-purple-01g gl-p-6">
        <h4 class="gl-mb-2 gl-text-strong">
          {{ s__('Debug|Rendered Component') }}
        </h4>
        <p class="gl-text-subtle">
          {{
            s__(
              'Debug|This section renders the selected component using the provided mock props. It’s useful for testing how the component behaves and looks with different inputs.',
            )
          }}
        </p>
        <gl-loading-icon v-if="loading" size="lg" />
        <div v-else class="gl-rounded gl-border gl-border-brand-purple-01g gl-p-4">
          <component-renderer
            :key="rendererKey"
            :file-path="filePath"
            :mock-props="propsForRendering"
            :mock-provide="mockProvide"
            @error="handleRendererError"
          />
        </div>
      </div>

      <!-- Mock Props Editor Section -->
      <div class="gl-flex-1 gl-p-6">
        <h4 class="gl-mb-2 gl-text-strong">
          {{ s__('Debug|Mock Props Editor') }}
        </h4>
        <p class="gl-text-subtle">
          {{
            s__(
              'Debug|Use this section to edit the mock props passed to the component. This is especially useful for testing edge cases or verifying how the component handles dynamic inputs.',
            )
          }}
        </p>
        <mock-props-editor
          :props="props"
          :provide="mockProvide"
          @update:props="handlePropsUpdate"
          @update:provide="handleProvideUpdate"
          @reload="handleReloadProvide"
        />
      </div>
    </div>

    <!-- Placeholder Section -->
    <div v-else class="gl-flex gl-h-full gl-items-center gl-justify-center">
      <p class="gl-text-subtle">
        {{ s__('Debug|Please select a component from the list to preview.') }}
      </p>
    </div>
  </div>
</template>
