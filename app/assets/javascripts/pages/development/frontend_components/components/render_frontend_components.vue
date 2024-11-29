<script>
import {
  GlCollapsibleListbox,
  GlTooltip,
  GlForm,
  GlFormGroup,
  GlFormInput,
  GlLoadingIcon,
} from '@gitlab/ui';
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
    GlLoadingIcon,
    ComponentRenderer,
  },
  data() {
    return {
      filePath: '',
      errorMessage: null,
      loading: false,
      searchResults: Object.keys(mockProps),
      props: {},
      displayProps: {},
      mockProvide: {},
    };
  },
  computed: {
    propsForRendering() {
      return Object.entries(this.displayProps).reduce((acc, [key, value]) => {
        let parsedValue;
        try {
          if (typeof this.props[key] === 'number') {
            parsedValue = Number(value);
          } else if (typeof this.props[key] === 'boolean') {
            parsedValue = value === 'true';
          } else if (Array.isArray(this.props[key]) || typeof this.props[key] === 'object') {
            parsedValue = JSON.parse(value);
          } else {
            parsedValue = value;
          }
        } catch {
          parsedValue = value; // Fallback to string
        }
        acc[key] = parsedValue;
        return acc;
      }, {});
    },
  },
  watch: {
    filePath: {
      immediate: true,
      async handler(newFilePath) {
        this.loading = true;
        await this.syncMockProps(newFilePath);
        this.loading = false;
      },
    },
  },
  methods: {
    async syncMockProps(newFilePath) {
      if (!newFilePath) {
        this.props = {};
        this.displayProps = {};
        this.errorMessage = s__('ErrorLog|Please select a file path.');
        return;
      }

      this.errorMessage = null;

      try {
        const mock = mockProps[newFilePath] || {};
        this.mockProvide = mock.provide;
        this.props = { ...mock.props };
        this.displayProps = Object.entries(mock.props || {}).reduce((acc, [key, value]) => {
          acc[key] =
            Array.isArray(value) || typeof value === 'object' || typeof value === 'boolean'
              ? JSON.stringify(value)
              : value;
          return acc;
        }, {});
      } catch (e) {
        this.errorMessage = s__('ErrorLog|Failed to load props.');
      }
    },
    handleSearch(query) {
      this.searchResults = Object.keys(mockProps).filter((key) =>
        key.toLowerCase().includes(query.toLowerCase()),
      );
    },
    handlePropUpdate(key, updateValue) {
      let tempValue;

      try {
        if (Array.isArray(this.props[key])) {
          tempValue = JSON.parse(updateValue);
          if (!Array.isArray(tempValue)) throw new Error();
        } else if (typeof this.props[key] === 'number') {
          tempValue = Number(updateValue);
        } else if (typeof this.props[key] === 'boolean') {
          tempValue = String(updateValue) === 'true';
        } else if (typeof this.props[key] === 'object') {
          tempValue = JSON.parse(updateValue);
          if (typeof tempValue !== 'object') throw new Error();
        } else {
          tempValue = updateValue;
        }

        this.props = { ...this.props, [key]: tempValue };
        this.displayProps = { ...this.displayProps, [key]: updateValue }; // Keep stringified version
      } catch (e) {
        console.error(e.message);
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
    <!-- File Path Selector -->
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
      />
    </div>

    <!-- Main Content -->
    <div v-if="filePath" class="gl-flex gl-flex-1">
      <!-- Component Renderer or Loading State -->
      <div class="gl-border-r gl-w-1/3 gl-border-gray-300 gl-p-4">
        <gl-loading-icon v-if="loading" size="lg" />
        <component-renderer
          v-else
          :file-path="filePath"
          :mock-props="propsForRendering"
          :mock-provide="mockProvide"
        />
      </div>

      <!-- Props Editor -->
      <div class="gl-w-1/3 gl-p-4">
        <h3 class="gl-mb-4 gl-font-bold">{{ s__('Titles|Props & Internal State') }}</h3>
        <gl-form>
          <gl-form-group
            v-for="(value, key) in displayProps"
            :key="key"
            :label="key"
            :label-for="`input-${key}`"
          >
            <gl-form-input
              :id="`input-${key}`"
              v-model="displayProps[key]"
              class="gl-rounded gl-w-full gl-border-gray-300"
              @input="handlePropUpdate(key, displayProps[key])"
            />
          </gl-form-group>
        </gl-form>
      </div>
    </div>
  </div>
</template>
