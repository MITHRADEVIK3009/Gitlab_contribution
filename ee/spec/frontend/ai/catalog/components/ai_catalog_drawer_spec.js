import { GlDrawer } from '@gitlab/ui';
import { shallowMountExtended } from 'helpers/vue_test_utils_helper';
import CatalogItemDrawer from 'ee/ai/catalog/components/ai_catalog_drawer.vue';

describe('CatalogItemDrawer', () => {
  let wrapper;

  const mockActiveItem = {
    id: '123',
    name: 'Test Catalog Item',
  };

  const createComponent = (props = {}) => {
    wrapper = shallowMountExtended(CatalogItemDrawer, {
      propsData: {
        activeItem: props.activeItem || mockActiveItem,
      },
    });
  };

  const findDrawer = () => wrapper.findComponent(GlDrawer);

  describe('with activeItem', () => {
    beforeEach(() => {
      createComponent();
    });

    it('renders drawer with correct props', () => {
      expect(findDrawer().props('open')).toBe(true);
    });

    it('displays the item name', () => {
      expect(wrapper.text()).toContain(mockActiveItem.name);
    });
  });
});
