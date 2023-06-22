<script>
import { GlCollapsibleListbox, GlDropdownDivider } from '@gitlab/ui';
import EscalationStatus from '~/sidebar/components/incidents/escalation_status.vue';
import glFeatureFlagMixin from '~/vue_shared/mixins/gl_feature_flags_mixin';
import { helpPagePath } from '~/helpers/help_page_helper';
import { i18nStatusText } from '../../constants';

export default {
  i18n: i18nStatusText,
  docsPath: helpPagePath('operations/incident_management/manage_incidents.html', {
    anchor: 'change-status',
  }),
  components: {
    EscalationStatus,
    GlDropdownDivider,
    GlCollapsibleListbox,
  },
  mixins: [glFeatureFlagMixin()],
  data() {
    return { isHelpVisible: false };
  },
  computed: {
    items() {
      return [
        {
          text: this.$options.i18n.learnMoreShort,
          href: this.$options.docsPath,
          ariaLabel: this.$options.i18n.learnMoreFull,
          extraAttrs: {
            ref: 'link',
          },
        },
      ];
    },
    showHeader() {
      return this.glFeatures.escalationPolicies;
    },
  },
  methods: {
    // Pass through to wrapped component
    show() {
      this.$refs.escalationStatus.show();
    },
    // Pass through to wrapped component
    hide() {
      this.$refs.escalationStatus.hide();
    },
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
  <escalation-status
    ref="escalationStatus"
    v-bind="$attrs"
    :prevent-dropdown-close="isHelpVisible"
    v-on="$listeners"
  >
    <template v-if="showHeader" #header>
      <gl-collapsible-listbox
        id="escalation-status-dropdown"
        ref="popover"
        :header-text="$options.i18n.dropdownHeader"
        :title="$options.i18n.dropdownHeader"
        icon="question-o"
        :items="items"
        placement="left"
        target="escalation-status-help"
        boundary="viewport"
        @show="showPopover"
        @hide="hidePopover"
      >
        <template #list-item>
          <span @click.stop.prevent>{{ $options.i18n.dropdownInfo }}</span>
        </template>
      </gl-collapsible-listbox>
      <gl-dropdown-divider />
    </template>
  </escalation-status>
</template>
