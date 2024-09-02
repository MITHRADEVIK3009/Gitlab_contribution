<script>
import { GlTooltipDirective } from '@gitlab/ui';
import InputCopyToggleVisibility from '~/vue_shared/components/form/input_copy_toggle_visibility.vue';
import LockedFormInput from './locked_form_input.vue';

export default {
  name: 'SigningTokenField',
  components: {
    InputCopyToggleVisibility,
    LockedFormInput,
  },
  directives: {
    GlTooltip: GlTooltipDirective,
  },
  props: {
    signingToken: {
      type: String,
      required: true,
    },
    isFresh: {
      type: Boolean,
      required: true,
    },
    name: {
      type: String,
      required: true,
    },
  },
  computed: {
    isLocked() {
      return !this.isFresh;
    },
    formInputGroupProps() {
      return { name: this.name };
    },
  },
};
</script>

<template>
  <div>
    <locked-form-input
      v-if="isLocked"
      ref="input"
      :name="name"
      :value="signingToken"
      :label="__('Signing token')"
      input-id="webhook-signing-token"
    />
    <input-copy-toggle-visibility
      v-else
      :value="signingToken"
      :readonly="true"
      :form-input-group-props="formInputGroupProps"
      :label="__('Signing token')"
      input-id="webhook-signing-token"
    />
  </div>
</template>
