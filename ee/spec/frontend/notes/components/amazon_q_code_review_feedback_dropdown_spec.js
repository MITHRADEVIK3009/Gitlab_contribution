import { shallowMount, mount } from '@vue/test-utils';
import { GlButton, GlModal } from '@gitlab/ui';
import AmazonQCodeReviewFeedbackDropdown, {
  EVENT_CATEGORY,
  EVENT_ACTION,
} from 'ee/notes/components/amazon_q_code_review_feedback_dropdown.vue';

describe('AmazonQCodeReviewFeedbackDropdown', () => {
  let wrapper;

  const createComponent = (props = {}, mountFn = shallowMount) => {
    wrapper = mountFn(AmazonQCodeReviewFeedbackDropdown, {
      propsData: {
        noteId: '123',
        ...props,
      },
    });
  };

  beforeEach(() => {
    createComponent();
  });

  it('renders the feedback button', () => {
    expect(wrapper.findComponent(GlButton).exists()).toBe(true);
    expect(wrapper.findComponent(GlButton).text()).toContain('Provide feedback on code review');
  });

  it('renders the feedback modal', () => {
    expect(wrapper.findComponent(GlModal).exists()).toBe(true);
  });

  it('shows the feedback modal when button is clicked', () => {
    const showSpy = jest.fn();
    wrapper.vm.$refs.feedbackModal = { show: showSpy };

    wrapper.findComponent(GlButton).trigger('click');

    expect(showSpy).toHaveBeenCalled();
  });

  it('tracks feedback when submitted with correct event category and action', () => {
    const trackSpy = jest.spyOn(wrapper.vm, 'track');
    const feedbackData = {
      feedbackOptions: ['helpful'],
      extendedFeedback: 'Great review!',
    };

    // Simulate form submission
    wrapper.setData({
      selectedFeedbackOptions: feedbackData.feedbackOptions,
      extendedFeedback: feedbackData.extendedFeedback,
    });

    wrapper.vm.onFeedbackSubmit();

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

    wrapper.vm.trackFeedback({
      feedbackOptions: ['helpful'],
    });

    expect(wrapper.vm.feedbackReceived).toBe(true);
  });

  it('does not show the feedback button after feedback is received', async () => {
    await wrapper.setData({ feedbackReceived: true });

    expect(wrapper.findComponent(GlButton).exists()).toBe(false);
    expect(wrapper.find('.gl-text-gray-500').text()).toContain('Thanks for your feedback!');
  });

  it('defines EVENT_CATEGORY as amazon_q_code_review_feedback', () => {
    expect(EVENT_CATEGORY).toBe('amazon_q_code_review_feedback');
  });

  it('defines EVENT_ACTION as amazon_q', () => {
    expect(EVENT_ACTION).toBe('amazon_q');
  });

  describe('with full mount', () => {
    beforeEach(() => {
      createComponent({}, mount);
    });

    it('renders the checkbox options in the modal', () => {
      expect(wrapper.find('[data-testid="feedback-options"]').exists()).toBe(true);
    });

    it('renders the textarea for extended feedback', () => {
      expect(wrapper.find('textarea').exists()).toBe(true);
    });
  });
});
