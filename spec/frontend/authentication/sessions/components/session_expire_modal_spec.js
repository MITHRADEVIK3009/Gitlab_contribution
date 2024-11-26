import { GlModal } from '@gitlab/ui';
import { shallowMount } from '@vue/test-utils';
import { refreshCurrentPage } from '~/lib/utils/url_utility';
import SessionExpireModal from '~/authentication/sessions/components/session_expire_modal.vue';
import { INTERVAL_SESSION_MODAL } from '~/authentication/sessions/constants';
import waitForPromises from 'helpers/wait_for_promises';

jest.useFakeTimers();
jest.mock('~/lib/utils/url_utility');

describe('SessionExpireModal', () => {
  let wrapper;

  const sessionTimeout = INTERVAL_SESSION_MODAL;

  const createComponent = () => {
    wrapper = shallowMount(SessionExpireModal, {
      propsData: { sessionTimeout },
    });
  };

  const findModal = () => wrapper.findComponent(GlModal);

  beforeEach(() => {
    const now = Date.now();
    jest
      .spyOn(Date, 'now')
      .mockReturnValueOnce(now)
      .mockReturnValueOnce(now + INTERVAL_SESSION_MODAL);
  });

  it('does not show the modal', () => {
    createComponent();

    expect(findModal().props()).toMatchObject({
      visible: false,
      title: 'Your session has expired',
      actionPrimary: {
        text: 'Reload page',
      },
      actionCancel: {
        text: 'Cancel',
      },
    });
    expect(findModal().attributes()).toMatchObject({
      'aria-live': 'assertive',
    });
  });

  it('shows the modal triggered by time elapsed', async () => {
    jest.spyOn(global, 'setInterval');
    jest.spyOn(global, 'clearInterval');
    createComponent();

    await waitForPromises();
    expect(setInterval).toHaveBeenCalledTimes(1);
    expect(setInterval).toHaveBeenCalledWith(expect.any(Function), INTERVAL_SESSION_MODAL);

    jest.advanceTimersByTime(INTERVAL_SESSION_MODAL);
    await waitForPromises();

    expect(findModal().props('visible')).toBe(true);
    expect(clearInterval).toHaveBeenCalledTimes(1);
    expect(clearInterval).toHaveBeenCalledWith(expect.any(Number));
  });

  it('shows the modal triggered by changevisibility event', async () => {
    jest.spyOn(document, 'addEventListener');
    jest.spyOn(document, 'removeEventListener');
    createComponent();

    await waitForPromises();
    expect(document.addEventListener).toHaveBeenCalledTimes(1);
    expect(document.addEventListener).toHaveBeenCalledWith(
      'visibilitychange',
      expect.any(Function),
    );

    document.dispatchEvent(new Event('visibilitychange'));
    await waitForPromises();

    expect(findModal().props('visible')).toBe(true);
    expect(document.removeEventListener).toHaveBeenCalledTimes(1);
    expect(document.removeEventListener).toHaveBeenCalledWith(
      'visibilitychange',
      expect.any(Function),
    );
  });

  it('triggers a refresh of the current page', () => {
    createComponent();

    findModal().vm.$emit('primary');
    expect(refreshCurrentPage).toHaveBeenCalled();
  });
});
