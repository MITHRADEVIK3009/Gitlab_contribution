<script>
import { GlFormInputGroup, GlFormInput, GlFormGroup } from '@gitlab/ui';

export default {
  name: 'LockedFormInput',
  components: {
    GlFormInputGroup,
    GlFormInput,
    GlFormGroup,
  },
  props: {
    value: {
      type: String,
      required: false,
      default: '',
    },
    formInputGroupProps: {
      type: Object,
      required: false,
      default() {
        return {};
      },
    },
    name: {
      type: String,
      required: false,
      default: null,
    },
  },
  computed: {
    formInputClass() {
      return [
        '!gl-font-monospace !gl-cursor-default',
        'input-copy-show-disc',
        this.formInputGroupProps.class,
      ];
    },
  },
};
</script>

<template>
  <gl-form-group v-bind="$attrs">
    <gl-form-input-group>
      <gl-form-input
        ref="input"
        readonly
        :name="name"
        :class="formInputClass"
        v-bind="formInputGroupProps"
        :value="value"
        type="password"
      />
    </gl-form-input-group>
    <!-- eslint-disable-next-line @gitlab/vue-prefer-dollar-scopedslots -->
    <template v-for="slot in Object.keys($slots)" #[slot]>
      <slot :name="slot"></slot>
    </template>
  </gl-form-group>
</template>

<style>
.input-copy-show-disc {
  -webkit-text-security: disc;
}
</style>
