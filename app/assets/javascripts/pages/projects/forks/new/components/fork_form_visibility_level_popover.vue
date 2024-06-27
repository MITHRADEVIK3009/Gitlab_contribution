<script>
import { GlIcon, GlPopover } from '@gitlab/ui';
import { s__, __ } from '~/locale';
import { VISIBILITY_LEVELS_STRING_TO_INTEGER } from '~/visibility_level/constants';

export default {
  components: {
    GlIcon,
    GlPopover,
  },
  props: {
    identif: { type: String, required: true },
    visibilityLevel: { type: Number, required: true },
    visibilityLevelsRestrictedByAdmin: { type: Array, required: true },
  },
  i18n: {
    title: __('Visibility level not allowed'),
    contentVisibilityLevelRestrictedByAdmin: s__(
      'ForkProject|This visibility level has been restricted by your administrator.',
    ),
    contentVisibilityLevelDisallowedByParent: s__(
      'ForkProject|This visibility level is not allowed because the parent group has a more restrictive visibility level.',
    ),
    contentVisibilityLevelDisallowedByProjects: s__(
      'ForkProject|This visibility level is not allowed because a child of %{group_name} has a less restrictive visibility level. %{learn_more_link_start}Learn more%{learn_more_link_end}.',
      // % { group_name: form_model.name, learn_more_link_start: learn_more_link_start, learn_more_link_end: learn_more_link_end }
    ),
  },
  computed: {
    content() {
      if (this.isVisiblityLevelRestrictedByAdmin) {
        return this.$options.i18n.contentVisibilityLevelRestrictedByAdmin;
      }

      if (this.isVisiblityLevelDisallowedByParent) {
        return this.$options.i18n.contentVisibilityLevelDisallowedByParent;
      }

      if (this.isVisiblityLevelDisallowedByProjects) {
        return this.$options.i18n.contentVisibilityLevelDisallowedByProjects;
      }

      return s__('ForkProject|This visibility level is abled for unknown reason.');
    },
    isVisiblityLevelRestrictedByAdmin() {
      return this.visibilityLevelsRestrictedByAdmin.includes(
        VISIBILITY_LEVELS_STRING_TO_INTEGER[this.visibilityLevel],
      );
    },
    isVisiblityLevelDisallowedByParent() {
      return false;
    },
    isVisiblityLevelDisallowedByProjects() {
      return false;
    },
  },
};
</script>

<template>
  <span>
    <gl-icon :id="identif" ref="informationIcon" name="lock" />
    <gl-popover :target="identif" triggers="hover focus" :title="$options.i18n.title">
      {{ content }}
    </gl-popover>
  </span>
</template>
