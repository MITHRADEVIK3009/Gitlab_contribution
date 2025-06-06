<script>
import { GlDisclosureDropdownItem } from '@gitlab/ui';
import DuoChatFeedbackModal from 'ee/ai/components/duo_chat_feedback_modal.vue';
import Tracking from '~/tracking';
import { s__ } from '~/locale';

// Define constants for tracking
export const EVENT_CATEGORY = 'amazon_q_code_review_feedback';
export const EVENT_ACTION = 'amazon_q';

export default {
  name: 'AmazonQCodeReviewFeedback',
  components: {
    GlDisclosureDropdownItem,
    FeedbackModal: DuoChatFeedbackModal,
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
    };
  },
  computed: {
    feedbackText() {
      return s__('AmazonQ|Provide feedback on code review');
    },
  },
  methods: {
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
    showFeedbackModal() {
      this.$refs.feedbackModal.show();
    },
  },
};
</script>

<template>
  <gl-disclosure-dropdown-item
    v-if="!feedbackReceived"
    data-testid="amazon-q-feedback-button"
    @action="showFeedbackModal"
  >
    <template #list-item>
      {{ feedbackText }}
    </template>
  </gl-disclosure-dropdown-item>
  <feedback-modal
    v-if="!feedbackReceived"
    ref="feedbackModal"
    @feedback-submitted="trackFeedback"
  />
</template>
