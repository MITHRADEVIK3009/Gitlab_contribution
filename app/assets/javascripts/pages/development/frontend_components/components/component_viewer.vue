<script>
import { GlCollapsibleListbox, GlTooltip, GlLoadingIcon } from '@gitlab/ui';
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
  },
};
</script>

<template>
  <div class="gl-flex gl-h-screen gl-flex-col">
    <!-- File Path Selector -->
    <div class="gl-border-b gl-flex gl-flex-col gl-border-gray-300 gl-p-4">
      <label id="file-path-input-label" for="file-path-input" class="gl-mb-2 gl-font-bold">
        {{ s__('Debug|Component Path') }}
        <gl-tooltip target="file-path-input-label" class="gl-ml-2">
          {{ s__('Debug|Enter the full or partial file path of your component.') }}
        </gl-tooltip>
      </label>
      <gl-collapsible-listbox
        v-model="filePath"
        :items="listboxItems"
        :searchable="true"
        search-placeholder="Search for a file path..."
        header-text="Available Components"
        reset-button-label="Clear Selection"
        class="gl-mb-4 gl-w-full"
        start-opened
        fluid-width
        @search="handleSearch"
      />
    </div>

    <!-- Main Content -->
    <div v-if="filePath" class="gl-flex gl-flex-1">
      <!-- Component Renderer or Loading State -->
      <div class="gl-border-r gl-w-1/3 gl-border-gray-300 gl-p-4">
        <gl-loading-icon v-if="loading" size="lg" />
        <div v-else class="gl-rounded gl-border gl-border-gray-400 gl-p-4">
          <component-renderer
            :key="rendererKey"
            :file-path="filePath"
            :mock-props="propsForRendering"
            :mock-provide="mockProvide"
            @error="handleRendererError"
          />
        </div>
      </div>

      <!-- Mock Props Editor -->
      <mock-props-editor :props="props" :provide="mockProvide" @reload="reloadComponent" />
    </div>
  </div>
</template>
