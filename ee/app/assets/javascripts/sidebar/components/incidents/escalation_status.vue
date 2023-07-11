<script>
import EscalationStatus from '~/sidebar/components/incidents/escalation_status.vue';
import glFeatureFlagMixin from '~/vue_shared/mixins/gl_feature_flags_mixin';
import { i18nStatusHeaderText } from '../../constants';

export default {
  i18n: i18nStatusHeaderText,

  components: {
    EscalationStatus,
  },
  mixins: [glFeatureFlagMixin()],
  data() {
    // return { isHelpVisible: false };
  },
  computed: {
    showHeader() {
      return this.glFeatures.escalationPolicies;
    },
  },
  methods: {
    // // Pass through to wrapped component
    // show() {
    //   this.$refs.escalationStatus.show();
    // },
    // // Pass through to wrapped component
    // hide() {
    //   this.$refs.escalationStatus.hide();
    // },
    showPopover() {
      this.isHelpVisible = true;
    },
    hidePopover() {
      this.isHelpVisible = false;
    },
  },
};
</script>

<template>
  <escalation-status ref="escalationStatus" v-bind="$attrs" v-on="$listeners" />
</template>
