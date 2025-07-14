<script>
import { GlDrawer, GlButton, GlFormRadioGroup, GlFormRadio } from '@gitlab/ui';
import { __, s__ } from '~/locale';
import { DRAWER_Z_INDEX } from '~/lib/utils/constants';
import { getContentWrapperHeight } from '~/lib/utils/dom_utils';
import { findSelectedOptionValueByLabel } from './utils';
import { MERGE_METHOD_MERGE_COMMIT, MERGE_METHOD_REBASE_MERGE, MERGE_METHOD_FF } from './constants';

export default {
  DRAWER_Z_INDEX,
  i18n: {
    saveChanges: __('Save changes'),
    cancel: __('Cancel'),
    title: __('Merge method to use when merging into this branch'),
  },
  OPTIONS: [
    {
      value: MERGE_METHOD_MERGE_COMMIT,
      label: s__('ProjectSettings|Merge commit'),
      description: s__('ProjectSettings|Every merge creates a merge commit.'),
    },
    {
      value: MERGE_METHOD_REBASE_MERGE,
      label: s__('ProjectSettings|Merge commit with semi-linear history'),
      description: s__(
        'ProjectSettings|Merging is only allowed when the source branch is up-to-date with its target.',
      ),
    },
    {
      value: MERGE_METHOD_FF,
      label: s__('ProjectSettings|Fast-forward merge'),
      description: s__('ProjectSettings|Fast-forward merges only.'),
    },
  ],
  components: { GlDrawer, GlFormRadioGroup, GlButton, GlFormRadio },
  props: {
    isOpen: {
      type: Boolean,
      required: true,
    },
    isLoading: {
      type: Boolean,
      required: true,
    },
    selectedOption: {
      type: String,
      required: false,
      default: null,
    },
  },
  data() {
    return {
      selected: findSelectedOptionValueByLabel(this.$options.OPTIONS, this.selectedOption),
    };
  },
  computed: {
    getDrawerHeaderHeight() {
      return getContentWrapperHeight();
    },
    selectedOptionValue() {
      return findSelectedOptionValueByLabel(this.$options.OPTIONS, this.selectedOption);
    },
    hasChanged() {
      return !this.selectedOption || this.selected !== this.selectedOptionValue;
    },
  },
  methods: {
    submit() {
      this.$emit('submit', this.selected);
    },
  },
};
</script>

<template>
  <gl-drawer
    :header-height="getDrawerHeaderHeight"
    :z-index="$options.DRAWER_Z_INDEX"
    :open="isOpen"
    @ok="submit"
    v-on="$listeners"
  >
    <template #title>
      <h2 class="gl-my-0 gl-text-size-h2">{{ $options.i18n.title }}</h2>
    </template>

    <template #default>
      <gl-form-radio-group v-model="selected" class="gl-border-none !gl-pb-0">
        <gl-form-radio v-for="option in $options.OPTIONS" :key="option.value" :value="option.value">
          {{ option.label }}
          <template #help>{{ option.description }}</template>
        </gl-form-radio>
      </gl-form-radio-group>

      <div class="gl-flex gl-gap-3">
        <gl-button variant="confirm" :disabled="!hasChanged" :loading="isLoading" @click="submit">
          {{ $options.i18n.saveChanges }}
        </gl-button>
        <gl-button variant="confirm" category="secondary" @click="$emit('close')">
          {{ $options.i18n.cancel }}
        </gl-button>
      </div>
    </template>
  </gl-drawer>
</template>
