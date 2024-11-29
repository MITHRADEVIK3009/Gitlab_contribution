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
      errorMessage: null,
      loading: false,
      searchResults: Object.keys(mockProps),
      propsForRendering: {},
    };
  },
  computed: {
    propsForRendering() {
      //makes display props into correct object and value tpyes
      return this.displayProps;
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
      if (mock?.props) {
        // bug this needs to converter object and array prop vlaue into a string
        this.displayProps = { ...mock.props };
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
      const oldValue = this.propsForRendering[key];
      let tempValue;

      try {
        if (updateValue === '') {
          this.displayProps = { ...this.props, [key]: undefined };
          return;
        }

        if (Array.isArray(oldValue)) {
          tempValue = JSON.parse(updateValue);
          if (!Array.isArray(tempValue)) throw new Error();
        } else if (typeof oldValue === 'number') {
          tempValue = Number(updateValue);
        } else if (typeof oldValue === 'boolean') {
          tempValue = typeof updateValue === 'boolean' ? updateValue : updateValue === 'true';
        } else if (typeof oldValue === 'object') {
          tempValue = JSON.parse(updateValue);
          if (typeof tempValue !== 'object') throw new Error();
        } else {
          tempValue = updateValue;
        }
        this.props = { ...this.props, [key]: tempValue };

        this.propsForRendering = { ...this.props };
      } catch (e) {
        this.errorMessage = s__(
          'ErrorLog|Invalid format. Ensure proper JSON syntax for arrays and objects.',
        );
      }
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
        :props="propsForRendering"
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
