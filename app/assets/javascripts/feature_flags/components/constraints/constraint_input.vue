<script>
import { GlFormGroup, GlFormInput } from '@gitlab/ui';
import DatetimePicker from '~/admin/broadcast_messages/components/datetime_picker.vue';

export default {
  components: {
    DatetimePicker,
    GlFormGroup,
    GlFormInput,
  },
  props: {
    operatorType: {
      type: String,
      required: true,
    },
    value: {
      type: [String, Number, Date, Array],
      required: true,
    },
  },
  methods: {
    onChange(value) {
      this.$emit('change', value);
    },
  },
};
</script>
<template>
  <gl-form-group label="Value">
    <gl-form-input
      v-if="operatorType === 'numeric'"
      v-bind="$attrs"
      type="number"
      :value="value"
      @input="onChange"
    />

    <gl-form-input
      v-if="operatorType === 'string'"
      v-bind="value"
      :value="value"
      minlen="1"
      @input="onChange"
    />

    <datetime-picker
      v-if="operatorType === 'date'"
      v-bind="$attrs"
      type="datetime-local"
      :value="value"
      @input="onChange"
    />
  </gl-form-group>
</template>
