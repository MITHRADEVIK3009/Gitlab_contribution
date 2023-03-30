import { GlDisclosureDropdown } from '@gitlab/ui';
import { shallowMount } from '@vue/test-utils';
import PreviewDropdown from '~/batch_comments/components/preview_dropdown.vue';
import store from '~/mr_notes/stores';
import { createDraft } from '../mock_data';

jest.mock('~/behaviors/markdown/render_gfm');
jest.mock('~/mr_notes/stores', () => jest.requireActual('helpers/mocks/mr_notes/stores'));

describe('Batch comments publish dropdown component', () => {
  let wrapper;
  const draft = createDraft();

  beforeEach(() => {
    store.reset();

    const drafts = [draft, { ...draft, id: 2 }];
    store.getters['batchComments/draftsCount'] = drafts.length;
    store.getters['batchComments/sortedDrafts'] = drafts;
  });

  function createComponent() {
    wrapper = shallowMount(PreviewDropdown, {
      mocks: {
        $store: store,
      },
      stubs: { GlDisclosureDropdown },
    });
  }

  it('renders list of drafts', () => {
    createComponent();

    expect(wrapper.findComponent(GlDisclosureDropdown).props('items')).toMatchObject([
      draft,
      { ...draft, id: 2 },
    ]);
  });

  it('renders draft count in dropdown title', () => {
    createComponent();

    expect(wrapper.findComponent(GlDisclosureDropdown).text()).toEqual('2 pending comments');
  });
});
