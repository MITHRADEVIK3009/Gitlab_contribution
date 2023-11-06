<script>
import { GlCollapsibleListbox } from '@gitlab/ui';
import { s__ } from '~/locale';
import ColorItem from './color_item.vue';
import { ISSUABLE_COLORS } from './constants';

export default {
  i18n: {
    assignColor: s__('ColorWidget|Assign epic color'),
  },
  ISSUABLE_COLORS,
  components: {
    ColorItem,
    GlCollapsibleListbox,
  },
  props: {
    selectedColor: {
      type: String,
      required: true,
    },
    startOpened: {
      type: Boolean,
      required: false,
      default: false,
    },
  },
  methods: {
    setColor(e) {
      this.$emit('updateSelectedColor', e);
    },
  },
};
</script>

<template>
  <gl-collapsible-listbox
    :start-opened="startOpened"
    :items="$options.ISSUABLE_COLORS"
    :header-text="$options.i18n.assignColor"
    :selected="selectedColor"
    class="gl-w-full"
    @select="setColor"
  >
    <template #list-item="{ item }">
      <color-item :color="item.value" :title="item.text" />
    </template>
  </gl-collapsible-listbox>
</template>
