import { shallowMount } from '@vue/test-utils';
import SamlReloadModal from 'ee/saml_sso/components/saml_reload_modal.vue';
import { getExpiringSamlSession } from 'ee/saml_sso/saml_sessions';
import waitForPromises from 'helpers/wait_for_promises';
import SessionExpireModal from '~/authentication/sessions/components/session_expire_modal.vue';

jest.mock('ee/saml_sso/saml_sessions', () => ({
  getExpiringSamlSession: jest.fn(),
}));

describe('SamlReloadModal', () => {
  let wrapper;

  const samlSessionsUrl = '/test.json';

  const createComponent = () => {
    wrapper = shallowMount(SamlReloadModal, {
      propsData: { samlProviderId: 1, samlSessionsUrl },
    });
  };

  const findModal = () => wrapper.findComponent(SessionExpireModal);

  describe('when there is no expiring SAML session', () => {
    it('does not render modal', () => {
      createComponent();

      expect(findModal().exists()).toBe(false);
    });
  });

  describe('when there is a expiring SAML sessions', () => {
    it('renders the modal', async () => {
      const timeRemainingMs = 1000;
      getExpiringSamlSession.mockResolvedValue({ timeRemainingMs });
      createComponent();
      await waitForPromises();

      expect(findModal().props()).toMatchObject({
        message:
          'Your SAML session has expired. Please, reload the page and sign in again, if necessary.',
        sessionTimeout: timeRemainingMs,
        title: 'Your SAML session has expired',
      });
    });
  });
});
