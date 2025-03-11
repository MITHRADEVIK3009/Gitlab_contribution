<script>
import { GlButton, GlFormCombobox, GlFormGroup, GlFormSelect } from '@gitlab/ui';
import { __, s__ } from '~/locale';
import { CONSTRAINT_OPERATOR_SELECTIONS } from '~/feature_flags/constants';
import ConstraintInput from './constraint_input.vue';

const DEFAULT_VALUES = {
  numeric: 0,
  // FIXME: No UI for seconds currently, so set them to zero for consistency.
  date: (() => {
    const date = new Date();
    date.setSeconds(0, 0);
    return date;
  })(),
  string: '',
  array: [],
};

export function getOperatorType(operator) {
  if (operator.startsWith('NUM')) {
    return 'numeric';
  }
  if (operator.startsWith('DATE')) {
    return 'date';
  }
  if (operator.startsWith('STR')) {
    return 'string';
  }
  return 'array';
}

export default {
  components: {
    ConstraintInput,
    GlButton,
    GlFormCombobox,
    GlFormGroup,
    GlFormSelect,
  },
  i18n: {
    delete: __('Delete'),
    contextName: s__('FeatureFlagConstraint|Context field'),
    operator: s__('FeatureFlagConstraint|Operator'),
  },
  props: {
    constraint: {
      type: Object,
      required: true,
    },
    index: {
      type: Number,
      required: true,
    },
  },
  computed: {
    operatorType() {
      return getOperatorType(this.constraint.operator);
    },
  },
  methods: {
    setContextName(contextName) {
      this.update({
        ...this.constraint,
        contextName,
      });
    },
    setOperator(operator) {
      const newValueType = getOperatorType(operator);
      const newConstraint = {
        ...this.constraint,
        operator,
      };

      if (getOperatorType(this.constraint.operator) !== newValueType) {
        newConstraint.value = DEFAULT_VALUES[newValueType];
      }

      this.update(newConstraint);
    },
    setValue(value) {
      this.update({
        ...this.constraint,
        value,
      });
    },
    update(newValue) {
      this.$emit('change', newValue, this.index);
    },
  },
  operatorTypes: CONSTRAINT_OPERATOR_SELECTIONS,
  contextNames: ['userId', 'sessionId'],
};
</script>
<template>
  <div
    class="gl-my-3 gl-flex gl-flex-col gl-gap-5 gl-border-b-1 gl-border-b-default gl-border-b-solid md:gl-flex-row"
  >
    <gl-form-combobox
      :value="constraint.contextName"
      width="md"
      :label-text="$options.i18n.contextName"
      :token-list="$options.contextNames"
      @input="setContextName"
    />

    <gl-form-group :label="$options.i18n.operator">
      <gl-form-select
        :value="constraint.operator"
        width="sm"
        :options="$options.operatorTypes"
        @change="setOperator"
      />
    </gl-form-group>

    <constraint-input :value="constraint.value" :operator-type="operatorType" @change="setValue" />
    <p>{{ constraint.value }}</p>

    <div class="align-self-center gl-ml-auto">
      <gl-button
        data-testid="delete-strategy-button"
        variant="danger"
        icon="remove"
        :aria-label="$options.i18n.delete"
        @click="$emit('delete')"
      />
    </div>
  </div>
</template>
