<script>
import { GlButton, GlTooltipDirective } from '@gitlab/ui';
import { s__, __ } from '~/locale';
import glFeatureFlagsMixin from '~/vue_shared/mixins/gl_feature_flags_mixin';
// Summarize comments button! yeah.
export default {
  components: {
    GlButton,
  },
  directives: {
    GlTooltip: GlTooltipDirective,
  },
  // mixins: [glFeatureFlagsMixin()],
  inject: ['summarizeClientSubscriptionId'],
  props: {
    resourceGlobalId: {
      type: String,
      required: true,
    },
    loading: {
      type: Boolean,
      default: false,
      required: false,
    },
    note: {
      type: Object,
      required: false,
      default: null
    }
  },
  data() {
  },
  destroyed() {
  },
  methods: {
    async onClick() {
      console.log("*****FIX BUTTON CLICKED*****")
      console.log(this.note)
      try {
        this.loading = true;
        const response = await fetch('/-/amazon_q/fix', {
          method: 'POST',
          headers: {
            'Content-Type': 'application/json',
            'X-CSRF-Token': document.querySelector('meta[name="csrf-token"]').content
          },
          body: JSON.stringify({
            note: this.note
          })
        });

        if (!response.ok) {
          throw new Error('Network response was not ok');
        }

        const data = await response.json();
        // Handle the response data as needed
        console.log('Fix request successful:', data);
      } catch (error) {
        console.error('Error sending fix request:', error);
        // Handle the error (e.g., show an error message to the user)
      } finally {
        this.loading = false;
      }
    },
  },
  i18n: {
    button: "Fix",
    tooltip: "Fix",
  },
};
</script>
<template>
  <gl-button
    v-gl-tooltip
    icon="tanuki-ai"
    :disabled="loading"
    :loading="loading"
    :title="$options.i18n.tooltip"
    :aria-label="$options.i18n.tooltip"
    @click="onClick"
    @mouseout="hideTooltips"
  >
    {{ $options.i18n.button }}
  </gl-button>
</template>
