<script>
import { GlCollapsibleListbox, GlTooltip, GlLoadingIcon, GlAlert } from '@gitlab/ui';
import { s__ } from '~/locale';
import mockProps from '../mock_props';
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
      errorMessage: null,
      loading: false,
      searchResults: Object.keys(mockProps),
      props: {},
      mockProvide: {},
      rendererKey: 0, // Used to force re-render of the ComponentRenderer
    };
  },
  computed: {
    propsForRendering() {
      return this.props; // Pass the props as they are
    },
    listboxItems() {
      return this.searchResults.map((path) => ({ text: path, value: path }));
    },
  },
  watch: {
    filePath: {
      immediate: true,
      async handler(newFilePath) {
        this.loading = true;
        await this.syncMockProps(newFilePath);
        this.loading = false;
        this.updateURLState();
      },
    },
  },
  created() {
    this.loadFromURL();
  },
  methods: {
    async syncMockProps(newFilePath) {
      if (!newFilePath) {
        this.resetMockData();
        this.errorMessage = s__('Debug|Please select a file path.');
        return;
      }

      this.errorMessage = null;

      try {
        const mock = mockProps[newFilePath] || {};
        this.mockProvide = mock.provide || {};
        this.props = { ...mock.props };
      } catch {
        this.errorMessage = s__('Debug|Failed to load props.');
      }
    },
    resetMockData() {
      this.props = {};
      this.mockProvide = {};
    },
    handleSearch(query) {
      this.searchResults = Object.keys(mockProps).filter((key) =>
        key.toLowerCase().includes(query.toLowerCase()),
      );
    },
    reloadComponent() {
      this.rendererKey += 1; // Increment the key to force re-render
    },
    updateURLState() {
      const params = new URLSearchParams();

      if (this.filePath) params.set('filePath', this.filePath);

      const newURL = `${window.location.pathname}?${params.toString()}`;
      window.history.pushState({}, '', newURL);
    },
    loadFromURL() {
      const params = new URLSearchParams(window.location.search);

      if (params.has('filePath')) {
        this.filePath = params.get('filePath');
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
      // Optionally handle any specific logic when the reload event is triggered
      this.reloadComponent();
    },
  },
};
</script>

<script>
import { GlCollapsibleListbox, GlTooltip, GlLoadingIcon, GlAlert } from '@gitlab/ui';
import { s__ } from '~/locale';
import mockProps from '../mock_props';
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
      errorMessage: null,
      loading: false,
      searchResults: Object.keys(mockProps),
      props: {},
      mockProvide: {},
      rendererKey: 0, // Used to force re-render of the ComponentRenderer
    };
  },
  computed: {
    propsForRendering() {
      return this.props; // Pass the props as they are
    },
    listboxItems() {
      return this.searchResults.map((path) => ({ text: path, value: path }));
    },
  },
  watch: {
    filePath: {
      immediate: true,
      async handler(newFilePath) {
        this.loading = true;
        await this.syncMockProps(newFilePath);
        this.loading = false;
        this.updateURLState();
      },
    },
  },
  created() {
    this.loadFromURL();
  },
  methods: {
    async syncMockProps(newFilePath) {
      if (!newFilePath) {
        this.resetMockData();
        this.errorMessage = s__('Debug|Please select a file path.');
        return;
      }

      this.errorMessage = null;

      try {
        const mock = mockProps[newFilePath] || {};
        this.mockProvide = mock.provide || {};
        this.props = { ...mock.props };
      } catch {
        this.errorMessage = s__('Debug|Failed to load props.');
      }
    },
    resetMockData() {
      this.props = {};
      this.mockProvide = {};
    },
    handleSearch(query) {
      this.searchResults = Object.keys(mockProps).filter((key) =>
        key.toLowerCase().includes(query.toLowerCase()),
      );
    },
    reloadComponent() {
      this.rendererKey += 1; // Increment the key to force re-render
    },
    updateURLState() {
      const params = new URLSearchParams();

      if (this.filePath) params.set('filePath', this.filePath);

      const newURL = `${window.location.pathname}?${params.toString()}`;
      window.history.pushState({}, '', newURL);
    },
    loadFromURL() {
      const params = new URLSearchParams(window.location.search);

      if (params.has('filePath')) {
        this.filePath = params.get('filePath');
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
      // Optionally handle any specific logic when the reload event is triggered
      this.reloadComponent();
    },
  },
};
</script>

<template>
  <div class="gl-flex gl-h-screen gl-flex-col">
    <!-- Page Introduction -->
    <div class="gl-flex gl-flex-col gl-p-6">
      <h1 class="gl-mb-2 gl-text-heading">
        {{ s__('Debug|Component Viewer') }}
      </h1>
      <p class="gl-text-subtle">
        {{
          s__(
            'Debug|This page allows you to select and preview Vue components, edit their mock props, and see how they behave in real time. It’s a useful tool for debugging, testing, and iterating on component designs in a sandboxed environment.',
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
        start-opened
        fluid-width
        @search="handleSearch"
      />
    </div>

    <!-- Error Alert Section -->
    <gl-alert
      v-if="errorMessage"
      :dismissible="true"
      variant="danger"
      class="gl-mb-4 gl-text-danger"
    >
      {{ errorMessage }}
    </gl-alert>

    <!-- Main Content Section -->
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
