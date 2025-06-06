<script>
import { GlButton, GlModal, GlFormCheckboxGroup, GlFormGroup, GlFormTextarea } from '@gitlab/ui';
import Tracking from '~/tracking';
import { __, s__ } from '~/locale';

// Define constants for tracking
export const EVENT_CATEGORY = 'amazon_q_code_review_feedback';
export const EVENT_ACTION = 'amazon_q';

export const feedbackOptions = [
  {
    text: __('Helpful'),
    value: 'helpful',
  },
  {
    text: __('Unhelpful or irrelevant'),
    value: 'unhelpful',
  },
  {
    text: __('Factually incorrect'),
    value: 'incorrect',
  },
  {
    text: __('Too long'),
    value: 'long',
  },
  {
    text: __('Abusive or offensive'),
    value: 'abuse',
  },
  {
    text: __('Something else'),
    value: 'other',
  },
];

const i18n = {
  MODAL_TITLE: s__('AmazonQ|Give feedback on code review'),
  MODAL_DESCRIPTION: s__(
    'AmazonQ|To help improve the quality of Amazon Q code reviews, send your feedback to the AWS team.',
  ),
  MODAL_OPTIONS_LABEL: s__('AmazonQ|How was the code review?'),
  MODAL_MORE_LABEL: __('More information'),
  MODAL_MORE_PLACEHOLDER: s__('AmazonQ|How could the code review be improved?'),
  FEEDBACK_BUTTON_TEXT: s__('AmazonQ|Provide feedback on code review'),
  FEEDBACK_THANKS: s__('AmazonQ|Thanks for your feedback!'),
};

export default {
  name: 'AmazonQCodeReviewFeedbackDropdown',
  components: {
    GlButton,
    GlModal,
    GlFormCheckboxGroup,
    GlFormGroup,
    GlFormTextarea,
  },
  mixins: [Tracking.mixin({ category: EVENT_CATEGORY })],
  props: {
    noteId: {
      type: [String, Number],
      required: true,
    },
    noteAuthorId: {
      type: [String, Number],
      required: false,
      default: null,
    },
  },
  data() {
    return {
      feedbackReceived: false,
      selectedFeedbackOptions: [],
      extendedFeedback: '',
    };
  },
  methods: {
    showFeedbackModal() {
      this.$refs.feedbackModal.show();
    },
    onFeedbackSubmit() {
      if (this.selectedFeedbackOptions.length) {
        this.trackFeedback({
          feedbackOptions: this.selectedFeedbackOptions,
          extendedFeedback: this.extendedFeedback,
        });
        this.$refs.feedbackModal.hide();
      }
    },
    onFeedbackCanceled() {
      this.$refs.feedbackModal.hide();
    },
    trackFeedback({ feedbackOptions, extendedFeedback } = {}) {
      this.track(EVENT_ACTION, {
        label: 'code_review_feedback',
        property: feedbackOptions,
        extra: {
          extendedFeedback,
          note_id: this.noteId,
        },
      });

      this.feedbackReceived = true;
      this.$emit('feedback-submitted');
    },
  },
  i18n,
  feedbackOptions,
  actions: {
    primary: {
      text: __('Submit'),
    },
    cancel: {
      text: __('Cancel'),
    },
  },
};
</script>

<template>
  <div class="gl-new-dropdown-components amazon-q-feedback-dropdown">
    <div v-if="!feedbackReceived" class="gl-display-flex gl-align-items-center">
      <gl-button
        variant="link"
        size="small"
        class="gl-text-gray-500!"
        data-testid="amazon-q-feedback-button"
        @click="showFeedbackModal"
      >
        {{ $options.i18n.FEEDBACK_BUTTON_TEXT }}
      </gl-button>
    </div>
    <div v-else class="gl-display-flex gl-align-items-center">
      <span class="gl-text-gray-500">{{ $options.i18n.FEEDBACK_THANKS }}</span>
    </div>

    <gl-modal
      ref="feedbackModal"
      modal-id="amazonQFeedbackModal"
      :title="$options.i18n.MODAL_TITLE"
      :action-primary="$options.actions.primary"
      :action-cancel="$options.actions.cancel"
      :visible="false"
      size="sm"
      @primary="onFeedbackSubmit"
      @canceled="onFeedbackCanceled"
    >
      <p>{{ $options.i18n.MODAL_DESCRIPTION }}</p>
      <gl-form-group
        :label="$options.i18n.MODAL_OPTIONS_LABEL"
        :optional="false"
        data-testid="feedback-options"
      >
        <gl-form-checkbox-group
          v-model="selectedFeedbackOptions"
          :options="$options.feedbackOptions"
        />
      </gl-form-group>
      <gl-form-group :label="$options.i18n.MODAL_MORE_LABEL" optional>
        <gl-form-textarea
          v-model="extendedFeedback"
          :placeholder="$options.i18n.MODAL_MORE_PLACEHOLDER"
          no-resize
        />
      </gl-form-group>
    </gl-modal>
  </div>
</template>

<style scoped>
.amazon-q-feedback-dropdown {
  margin-top: 8px;
  margin-bottom: 8px;
}
</style>
