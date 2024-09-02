import { mount } from '@vue/test-utils';
import { GlAlert } from '@gitlab/ui';
import { nextTick } from 'vue';
import SigningTokenApp from '~/signing_token/components/signing_token_app.vue';
import InputCopyToggleVisibility from '~/vue_shared/components/form/input_copy_toggle_visibility.vue';
import LockedFormInput from '~/signing_token/components/locked_form_input.vue';
import * as randomHashModule from '~/lib/utils/random_hash';
import { mockRandomHash, clearRandomHashMock } from './helpers';

describe('SigningTokenApp', () => {
  let wrapper;

  const createComponent = (props = {}) => {
    wrapper = mount(SigningTokenApp, {
      propsData: {
        initializeSigningToken: false,
        existingSigningToken: '',
        paramName: 'test_param',
        ...props,
      },
    });
  };

  beforeEach(() => {
    clearRandomHashMock();
    jest.spyOn(randomHashModule, 'randomHash').mockImplementation(mockRandomHash);
  });

  const MD5_HASH_REGEX = /^[a-f0-9]{32}$/;

  describe('Existing signing token behavior', () => {
    it('prevents viewing or copying when token exists and is not regenerated', () => {
      createComponent({ existingSigningToken: 'existing-token' });

      const lockedInput = wrapper.findComponent(LockedFormInput);
      expect(lockedInput.exists()).toBe(true);

      const toggleVisibilityButton = wrapper.find('[data-testid="toggle-visibility-button"]');
      const clipboardButton = wrapper.find('[data-testid="clipboard-button"]');

      expect(toggleVisibilityButton.exists()).toBe(false);
      expect(clipboardButton.exists()).toBe(false);
    });

    it('allows viewing and copying after regenerating an existing token', async () => {
      createComponent({ existingSigningToken: 'existing-token' });

      const regenerateButton = wrapper.findComponent(GlAlert).props('primaryButtonText');
      expect(regenerateButton).toBe('Regenerate token');

      await wrapper.findComponent(GlAlert).vm.$emit('primaryAction');
      await nextTick();

      const inputCopyToggle = wrapper.findComponent(InputCopyToggleVisibility);
      expect(inputCopyToggle.exists()).toBe(true);

      const toggleVisibilityButton = inputCopyToggle.find(
        '[data-testid="toggle-visibility-button"]',
      );
      const clipboardButton = inputCopyToggle.find('[data-testid="clipboard-button"]');

      expect(toggleVisibilityButton.exists()).toBe(true);
      expect(clipboardButton.exists()).toBe(true);
    });
  });

  describe('New signing token behavior', () => {
    it('generates and allows viewing/copying when initializeSigningToken is true', async () => {
      createComponent({ initializeSigningToken: true });
      await nextTick();

      const inputCopyToggle = wrapper.findComponent(InputCopyToggleVisibility);
      expect(inputCopyToggle.exists()).toBe(true);

      const toggleVisibilityButton = inputCopyToggle.find(
        '[data-testid="toggle-visibility-button"]',
      );
      const clipboardButton = inputCopyToggle.find('[data-testid="clipboard-button"]');

      expect(toggleVisibilityButton.exists()).toBe(true);
      expect(clipboardButton.exists()).toBe(true);
      expect(inputCopyToggle.props('value')).toMatch(MD5_HASH_REGEX);
    });

    it('starts blank and generates token on button click when no existing token', async () => {
      createComponent({ existingSigningToken: '', initializeSigningToken: false });

      let inputCopyToggle = wrapper.findComponent(InputCopyToggleVisibility);
      expect(inputCopyToggle.exists()).toBe(false);

      const generateButton = wrapper.findComponent(GlAlert).props('primaryButtonText');
      expect(generateButton).toBe('Generate token');

      await wrapper.findComponent(GlAlert).vm.$emit('primaryAction');
      await nextTick();

      inputCopyToggle = wrapper.findComponent(InputCopyToggleVisibility);
      expect(inputCopyToggle.exists()).toBe(true);

      const toggleVisibilityButton = inputCopyToggle.find(
        '[data-testid="toggle-visibility-button"]',
      );
      const clipboardButton = inputCopyToggle.find('[data-testid="clipboard-button"]');

      expect(toggleVisibilityButton.exists()).toBe(true);
      expect(clipboardButton.exists()).toBe(true);
      expect(inputCopyToggle.props('value')).toMatch(MD5_HASH_REGEX);
    });
  });

  describe('Snapshots', () => {
    it('matches snapshot when no token exists', () => {
      createComponent();
      expect(wrapper.element).toMatchSnapshot();
    });

    it('matches snapshot with existing token', () => {
      createComponent({ existingSigningToken: 'existing-token' });
      expect(wrapper.element).toMatchSnapshot();
    });

    it('matches snapshot when initializing with a new token', async () => {
      createComponent({ initializeSigningToken: true });
      await nextTick();
      expect(wrapper.element).toMatchSnapshot();
    });

    it('matches snapshot after generating a new token', async () => {
      createComponent();
      await wrapper.findComponent(GlAlert).vm.$emit('primaryAction');
      await nextTick();
      expect(wrapper.element).toMatchSnapshot();
    });
  });
});
