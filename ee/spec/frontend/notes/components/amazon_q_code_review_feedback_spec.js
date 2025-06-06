import { shallowMount, nextTick } from '@vue/test-utils';
import { GlDisclosureDropdownItem } from '@gitlab/ui';
import AmazonQCodeReviewFeedback, { EVENT_CATEGORY, EVENT_ACTION } from 'ee/notes/components/amazon_q_code_review_feedback.vue';
import DuoChatFeedbackModal from 'ee/ai/components/duo_chat_feedback_modal.vue';

describe('AmazonQCodeReviewFeedback', () => {
  let wrapper;

  const createComponent = (props = {}) => {
    wrapper = shallowMount(AmazonQCodeReviewFeedback, {
      propsData: {
        noteId: '123',
        ...props,
      },
      stubs: {
        FeedbackModal: true,
      },
    });
  };

  beforeEach(() => {
    createComponent();
  });

  it('renders the feedback button', () => {
    expect(wrapper.findComponent(GlDisclosureDropdownItem).exists()).toBe(true);
    expect(wrapper.findComponent(GlDisclosureDropdownItem).text()).toContain('Provide feedback on code review');
  });

  it('renders the feedback modal', () => {
    expect(wrapper.find('[ref="feedbackModal"]').exists()).toBe(true);
  });

  it('shows the feedback modal when button is clicked', () => {
    const showSpy = jest.fn();
    wrapper.vm.$refs.feedbackModal = { show: showSpy };
    
    wrapper.findComponent(GlDisclosureDropdownItem).vm.$emit('action');
    
    expect(showSpy).toHaveBeenCalled();
  });

  it('tracks feedback when submitted with correct event category and action', () => {
    const trackSpy = jest.spyOn(wrapper.vm, 'track');
    const feedbackData = {
      feedbackOptions: ['helpful'],
      extendedFeedback: 'Great review!',
    };
    
    wrapper.find('[ref="feedbackModal"]').vm.$emit('feedback-submitted', feedbackData);
    
    expect(trackSpy).toHaveBeenCalledWith(EVENT_ACTION, {
      label: 'code_review_feedback',
      property: feedbackData.feedbackOptions,
      extra: {
        extendedFeedback: feedbackData.extendedFeedback,
        note_id: '123',
      },
    });
    expect(wrapper.emitted('feedback-submitted')).toBeTruthy();
  });

  it('sets feedbackReceived to true after feedback is submitted', () => {
    expect(wrapper.vm.feedbackReceived).toBe(false);
    
    wrapper.find('[ref="feedbackModal"]').vm.$emit('feedback-submitted', {
      feedbackOptions: ['helpful'],
    });
    
    expect(wrapper.vm.feedbackReceived).toBe(true);
  });

  it('does not show the feedback button after feedback is received', async () => {
    wrapper.find('[ref="feedbackModal"]').vm.$emit('feedback-submitted', {
      feedbackOptions: ['helpful'],
    });
    
    await nextTick();
    
    expect(wrapper.findComponent(GlDisclosureDropdownItem).exists()).toBe(false);
  });

  it('defines EVENT_CATEGORY as amazon_q_code_review_feedback', () => {
    expect(EVENT_CATEGORY).toBe('amazon_q_code_review_feedback');
  });

  it('defines EVENT_ACTION as amazon_q', () => {
    expect(EVENT_ACTION).toBe('amazon_q');
  });
});
