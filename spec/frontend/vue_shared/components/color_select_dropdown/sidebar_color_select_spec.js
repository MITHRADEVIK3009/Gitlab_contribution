import { shallowMount } from '@vue/test-utils';
import { GlCollapsibleListbox } from '@gitlab/ui';
import { s__ } from '~/locale';

import SidebarColorSelect from '~/vue_shared/components/color_select_dropdown/sidebar_color_select.vue';
import { ISSUABLE_COLORS } from '~/vue_shared/components/color_select_dropdown/constants';

const defaultProps = {
  selectedColor: ISSUABLE_COLORS[0].value,
};

describe('LabelsSelectRoot', () => {
  let wrapper;

  const findListbox = () => wrapper.findComponent(GlCollapsibleListbox);

  const createComponent = ({ propsData } = {}) => {
    wrapper = shallowMount(SidebarColorSelect, {
      propsData: {
        ...defaultProps,
        ...propsData,
      },
      stubs: {
        GlCollapsibleListbox,
      },
    });
  };

  it('renders listbox', () => {
    createComponent();

    expect(findListbox().exists()).toBe(true);
  });

  it('renders correct props for listbox', () => {
    createComponent();

    expect(findListbox().props()).toMatchObject({
      startOpened: false,
      items: ISSUABLE_COLORS,
      headerText: s__('ColorWidget|Assign epic color'),
      selected: defaultProps.selectedColor,
      class: 'gl-w-full',
    });

    it('starts open when startOpen is true', () => {
      createComponent({ startOpened: true });
      expect(findListbox().props()).toMatchObject({
        startOpened: true,
      });
    });
  });

  it('handles selection of color', () => {
    createComponent();
    findListbox().vm.$emit('select', ISSUABLE_COLORS[1].value);
    expect(wrapper.emitted('updateSelectedColor')).toEqual([[ISSUABLE_COLORS[1].value]]);
  });
});
