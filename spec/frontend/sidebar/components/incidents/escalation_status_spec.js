import { GlCollapsibleListbox, GlListboxItem } from '@gitlab/ui';
import { shallowMount } from '@vue/test-utils';
import EscalationStatus from 'ee/sidebar/components/incidents/escalation_status.vue';
import InnerEscalationStatus from '~/sidebar/components/incidents/escalation_status.vue';
import { STATUS_LABELS, STATUS_TRIGGERED, STATUS_ACKNOWLEDGED } from '~/sidebar/constants';
import { i18nStatusHeaderText, STATUS_SUBTEXTS } from 'ee/sidebar/constants';

describe('EscalationStatus', () => {
  let wrapper;

  function createComponent({ escalationPolicies = true } = {}) {
    wrapper = shallowMount(EscalationStatus, {
      propsData: {
        status: STATUS_TRIGGERED,
      },
      
      provide: {
        glFeatures: {
          escalationPolicies,
        },
      },
    });
  }

  const findDropdownComponent = () => wrapper.findComponent(GlCollapsibleListbox);
  const findDropdownItem = (at) => wrapper.findAllComponents(GlListboxItem).at(at);

  const findInnerStatusComponent = () => wrapper.findComponent(InnerEscalationStatus);

  describe('when licensed features enabled', () => {
    beforeEach(() => {
      createComponent();
    });

    it('provides the dropdown header', () => {
      expect(findInnerStatusComponent().props('headerText')).toBe(i18nStatusHeaderText);
    });

    it('provides the status subtexts', () => {
      expect(findInnerStatusComponent().props('statusSubtexts')).toBe(STATUS_SUBTEXTS);
    });
  });

  describe('when licensed features disabled', () => {
    beforeEach(() => {
      createComponent({ escalationPolicies: false });
    });

    it("doesn't provide the dropdown header", () => {
      expect(findInnerStatusComponent().props('headerText')).toBe('');
    });

    it("doesn't provide the status subtexts", () => {
      expect(findInnerStatusComponent().props('statusSubtexts')).toEqual({});
    });
  });

  describe('status', () => {
    it('shows the current status', () => {
      createComponent({ value: STATUS_ACKNOWLEDGED });

      expect(findDropdownComponent().props('toggleText')).toBe(STATUS_LABELS[STATUS_ACKNOWLEDGED]);
    });

    it('shows the None option when status is null', () => {
      createComponent({ value: null });

      expect(findDropdownComponent().props('toggleText')).toBe('None');
    });
  });

  describe('events', () => {
    it('selects an item', () => {
      createComponent();
      findDropdownComponent().vm.$emit('select', STATUS_ACKNOWLEDGED);

      expect(wrapper.emitted().input[0][0]).toBe(STATUS_ACKNOWLEDGED);
    });
  });
  it('renders headerText when it is provided', () => {
    const headerText = 'some text';
    createComponent({ headerText });

    expect(findDropdownComponent().text()).toContain(headerText);
  });

  it('renders subtext when it is provided', () => {
    const subText = 'some subtext';
    const statusSubtexts = { [STATUS_ACKNOWLEDGED]: subText };
    createComponent({ statusSubtexts });

    expect(findDropdownItem(1).text()).toContain(subText);
  });
});
