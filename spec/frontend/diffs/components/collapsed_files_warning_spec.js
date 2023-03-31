import { shallowMount, mount } from '@vue/test-utils';
import { nextTick } from 'vue';
import CollapsedFilesWarning from '~/diffs/components/collapsed_files_warning.vue';
import { EVT_EXPAND_ALL_FILES } from '~/diffs/constants';
import eventHub from '~/diffs/event_hub';
import store from '~/mr_notes/stores';

import { getDiffFileMock } from '../mock_data/diff_file';

jest.mock('~/mr_notes/stores', () => jest.requireActual('helpers/mocks/mr_notes/stores'));

const propsData = {
  limited: true,
  mergeable: true,
  resolutionPath: 'a-path',
};

describe('CollapsedFilesWarning', () => {
  let wrapper;

  const getAlertActionButton = () =>
    wrapper.findComponent(CollapsedFilesWarning).find('button.gl-alert-action:first-child');
  const getAlertCloseButton = () => wrapper.findComponent(CollapsedFilesWarning).find('button');

  const createComponent = (props = {}, { full } = { full: false }) => {
    const mounter = full ? mount : shallowMount;
    wrapper = mounter(CollapsedFilesWarning, {
      propsData: { ...propsData, ...props },
      mocks: {
        $store: store,
      },
    });
  };

  describe('when there is more than one file', () => {
    beforeEach(() => {
      store.state.diffs.diffFiles = [getDiffFileMock(), getDiffFileMock()];
    });

    it.each`
      present  | dismissed
      ${false} | ${true}
      ${true}  | ${false}
    `('toggles the alert when dismissed is $dismissed', ({ present, dismissed }) => {
      createComponent({ dismissed });

      expect(wrapper.find('[data-testid="root"]').exists()).toBe(present);
    });

    it('dismisses the component when the alert "x" is clicked', async () => {
      createComponent({}, { full: true });

      expect(wrapper.find('[data-testid="root"]').exists()).toBe(true);

      getAlertCloseButton().element.click();

      await nextTick();

      expect(wrapper.find('[data-testid="root"]').exists()).toBe(false);
    });

    it(`emits the \`${EVT_EXPAND_ALL_FILES}\` event when the alert action button is clicked`, () => {
      createComponent({}, { full: true });

      jest.spyOn(eventHub, '$emit');

      getAlertActionButton().vm.$emit('click');

      expect(eventHub.$emit).toHaveBeenCalledWith(EVT_EXPAND_ALL_FILES);
    });
  });

  describe('when there is a single file', () => {
    beforeEach(() => {
      store.state.diffs.diffFiles = [getDiffFileMock()];
    });

    it('should not display', () => {
      createComponent();

      expect(wrapper.find('[data-testid="root"]').exists()).toBe(false);
    });
  });
});
