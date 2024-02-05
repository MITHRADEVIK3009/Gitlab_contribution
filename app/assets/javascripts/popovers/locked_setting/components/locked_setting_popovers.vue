<script>
import { GlPopover } from '@gitlab/ui';

export default {
  name: 'LockedSettingPopovers',
  components: {
    GlPopover,
  },
  data() {
    return {
      targets: [],
    };
  },
  mounted() {
    this.targets = [...document.querySelectorAll('.js-locked-settings-popover-target')].map(
      (el) => {
        const {
          dataset: { popoverData },
        } = el;

        const { title, content } = JSON.parse(popoverData);

        return {
          el,
          title,
          content,
        };
      },
    );
  },
};
</script>

<template>
  <div>
    <template v-for="({ el, title, content }, index) in targets">
      <gl-popover :key="index" :target="el" placement="top" show-close-button="true">
        <template #title>{{ title }}</template>
        <p>
          {{ content }}
        </p>
      </gl-popover>
    </template>
  </div>
</template>
