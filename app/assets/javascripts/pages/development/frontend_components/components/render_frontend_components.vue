<script>
import { s__, sprintf } from '~/locale'; // Import GitLab's i18n functions
import mockProps from '../mock_props'; // Import your mock props object

export default {
  data() {
    return {
      componentList: [], // List of all Vue component paths
      selectedComponent: null, // Path of the selected component
      component: null, // Dynamically loaded component
      props: {}, // Props for the selected component
      errorMessage: null, // Error message, if any
      errors: [], // Global error log
    };
  },
  async created() {
    // Global error handling for runtime errors
    window.onerror = ({ message, source, lineno, colno, error }) => {
      this.logError(
        sprintf(s__('ErrorLog|Runtime error: %{message} (%{source}:%{line}:%{col})'), {
          message,
          source,
          line: lineno,
          col: colno,
        }),
        error,
      );
    };

    // Global error handling for unhandled promise rejections
    window.onunhandledrejection = (event) => {
      this.logError(
        sprintf(s__('ErrorLog|Unhandled promise rejection: %{reason}'), {
          reason: event.reason,
        }),
      );
    };

    // Fetch the list of Vue components from your backend API
    try {
      const response = await fetch('/api/vue-components'); // Replace with your actual backend API endpoint
      this.componentList = await response.json();
    } catch (error) {
      this.logError(s__('ErrorLog|Failed to fetch components'), error);
    }
  },
  methods: {
    // Log an error to the errors array
    logError(message, error = null) {
      const errorDetails = {
        message,
        stack: error?.stack || '',
        timestamp: new Date().toISOString(),
      };
      this.errors.push(errorDetails);
    },

    // Select a component from the list
    async selectComponent(componentPath) {
      this.selectedComponent = componentPath;

      // Normalize the path for the mock props key
      const normalizedPath = componentPath.replace(/\//g, '');

      // Get mock props for the selected component
      const mock = mockProps[normalizedPath];
      if (!mock) {
        this.component = null;
        this.props = {};
        this.logError(
          sprintf(s__('ErrorLog|No mock props found for %{component}'), {
            component: componentPath,
          }),
        );
        return;
      }

      const { props } = mock;

      // Dynamically import the selected component
      try {
        // eslint-disable-next-line import/no-dynamic-require, no-unsanitized/method
        this.component = (await import(`@/${componentPath}`)).default;
        this.props = props;
        this.errorMessage = null;
      } catch (error) {
        this.component = null;
        this.props = {};
        this.logError(
          sprintf(s__('ErrorLog|Failed to load component %{component}'), {
            component: componentPath,
          }),
          error,
        );
      }
    },
  },
};
</script>

<template>
  <div class="flex flex-col h-screen">
    <!-- Top: File Explorer -->
    <div class="flex h-1/2 border-b border-gray-300">
      <!-- File Explorer -->
      <div class="w-1/3 border-r border-gray-300 p-4 overflow-y-auto">
        <h3 class="font-bold mb-4">{{ s__('Titles|Components') }}</h3>
        <ul class="space-y-2">
          <li
            v-for="component in componentList"
            :key="component"
            @click="selectComponent(component)"
          >
            {{ component }}
          </li>
        </ul>
      </div>

      <!-- Component Renderer -->
      <div class="flex-1 p-4">
        <h3 class="font-bold mb-4">{{ s__('Titles|Component Preview') }}</h3>
        <div v-if="errorMessage" class="text-red-500 font-bold">
          {{ errorMessage }}
        </div>
        <div v-else-if="component" class="border border-gray-300 p-4 rounded">
          <component :is="component" v-bind="props" />
        </div>
        <div v-else class="text-gray-500">
          {{ s__('Messages|Select a component to preview it') }}
        </div>
      </div>
    </div>

    <!-- Bottom: Error Log -->
    <div class="flex-1 bg-gray-100 p-4 overflow-y-auto">
      <h3 class="font-bold mb-4">{{ s__('Titles|Error Log') }}</h3>
      <ul class="space-y-2">
        <li v-for="error in errors" :key="error.timestamp" class="text-red-500">
          <strong>{{ error.timestamp }}</strong
          >: {{ error.message }}
          <pre class="bg-gray-200 p-2 rounded">{{ error.stack }}</pre>
        </li>
      </ul>
    </div>
  </div>
</template>

<style>
/* All styles have been replaced with TailwindCSS, so this section is intentionally left blank */
</style>
