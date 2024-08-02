import { GlSprintf } from '@gitlab/ui';
import { shallowMount } from '@vue/test-utils';
import DetailsRow from '~/vue_shared/components/registry/details_row.vue';
import component from '~/vue_shared/components/registry/details_table.vue';

describe('DetailsRow', () => {
  let wrapper;

  const findDetailsRow = () => wrapper.findComponent(DetailsRow);
  const findGlSprintf = () => wrapper.findComponent(GlSprintf);
  const findTableRows = () => wrapper.findAll('tbody tr');
  const detailsRowPropsData = {
    dashed: true,
    icon: 'clock',
    padding: 'gl-py-4',
  };
  const infoArray = [
    { label: 'Compiler', value: 'gcc' },
    { label: 'Version', value: '5.4' },
    { label: 'Lib', value: 'libstdc++' },
  ];

  const mountComponent = (props) => {
    wrapper = shallowMount(component, {
      propsData: {
        title: 'My title',
        info: infoArray,
        ...detailsRowPropsData,
        ...props,
      },
    });
  };

  describe('details-row', () => {
    it('contains a detail row', () => {
      mountComponent();
      expect(findDetailsRow().exists()).toBe(true);
    });

    it('passes the correct props to the details row', () => {
      mountComponent();
      expect(findDetailsRow().props()).toMatchObject(detailsRowPropsData);
    });
  });

  describe('gl-sprintf title', () => {
    it('contains a gl-sprintf', () => {
      mountComponent();
      expect(findGlSprintf().exists()).toBe(true);
    });

    it('passes the title as a message prop to gl-sprintf', () => {
      mountComponent();
      expect(findGlSprintf().attributes()).toMatchObject({ message: 'My title' });
    });
  });

  describe('info table rendering', () => {
    it('renders a row for each item in the info array', () => {
      mountComponent();
      const tableRows = findTableRows();
      expect(tableRows).toHaveLength(infoArray.length);

      infoArray.forEach((item, index) => {
        const labelCell = tableRows.at(index).find('td:first-child');
        const valueCell = tableRows.at(index).find('td:last-child');

        expect(labelCell.text()).toBe(item.label);
        expect(valueCell.text()).toBe(item.value);
      });
    });
  });
});
