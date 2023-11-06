import { GlCollapsibleListbox } from '@gitlab/ui';
import { shallowMount } from '@vue/test-utils';
import ColorSelectDropdown from '~/vue_shared/components/color_select_dropdown/color_select_dropdown.vue';
import { ISSUABLE_COLORS } from '~/vue_shared/components/color_select_dropdown/constants';
import ColorItem from '~/vue_shared/components/color_select_dropdown/color_item.vue';

import { color as defaultColor } from './mock_data';

const propsData = {
  selectedColor: defaultColor.value,
};

describe('ColorSelectDropdown', () => {
  let wrapper;

  const createComponent = (props) => {
    wrapper = shallowMount(ColorSelectDropdown, {
      propsData: { ...propsData, ...props },
    });
  };

  const findColorList = () => wrapper.findComponent(GlCollapsibleListbox);
  const findColorItem = () => wrapper.findComponent(ColorItem);

  it('renders color list', () => {
    createComponent();
    expect(findColorList().exists()).toBe(true);
    expect(findColorList().props('items')).toBe(ISSUABLE_COLORS);
    expect(findColorItem().props('color')).toBe(ISSUABLE_COLORS);
  });

  it('passes startsOpen prop', () => {
    const startOpened = true;
    createComponent({ startOpened });
    expect(findColorList().exists()).toBe(true);
    expect(findColorList().props('startOpened')).toBe(startOpened);
  });
});
