<script>
import { GlFormGroup, GlFormInput, GlLink } from '@gitlab/ui';
import { helpPagePath } from '~/helpers/help_page_helper';
import { __ } from '~/locale';
import { I18N_DELETION_PROTECTION } from '../constants';

export default {
  components: {
    GlFormGroup,
    GlFormInput,
    GlLink,
  },
  props: {
    deletionAdjournedPeriod: {
      type: Number,
      required: true,
    },
  },
  data() {
    return {
      formData: {
        deletionAdjournedPeriod: this.deletionAdjournedPeriod,
      },
      invalidFeedback: '',
    };
  },
  i18n: I18N_DELETION_PROTECTION,
  helpPath: helpPagePath('administration/settings/visibility_and_access_controls', {
    anchor: 'delayed-project-deletion',
  }),
  inputId: 'application_setting_deletion_adjourned_period',
  computed: {
    state() {
      return this.invalidFeedback === '' ? null : false;
    },
  },
  methods: {
    onInvalid(event) {
      event.preventDefault();

      if (this.formData.deletionAdjournedPeriod > 90) {
        this.invalidFeedback = __('The maximum is 90 days.');

        return;
      }

      if (this.formData.deletionAdjournedPeriod < 1) {
        this.invalidFeedback = __('The minimum is 1 day.');
      }
    },
  },
};
</script>
<template>
  <gl-form-group
    :label="$options.i18n.label"
    :label-for="$options.inputId"
    :state="state"
    :invalid-feedback="invalidFeedback"
  >
    <template #label-description>
      <span>{{ $options.i18n.helpText }}</span>
      <gl-link :href="$options.helpPath" target="_blank">{{ $options.i18n.learnMore }}</gl-link>
    </template>
    <div class="gl-display-flex gl-align-items-center">
      <gl-form-input
        :id="$options.inputId"
        v-model="formData.deletionAdjournedPeriod"
        name="application_setting[deletion_adjourned_period]"
        width="xs"
        type="number"
        :min="1"
        :max="90"
        :state="state"
        @invalid="onInvalid"
      />
      <span class="gl-ml-3">{{ $options.i18n.days }}</span>
    </div>
  </gl-form-group>
</template>
