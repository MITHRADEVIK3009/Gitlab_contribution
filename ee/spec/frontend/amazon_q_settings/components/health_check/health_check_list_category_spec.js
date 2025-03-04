import { shallowMountExtended } from 'helpers/vue_test_utils_helper';
import { probesByCategory } from 'ee/amazon_q_settings/components/health_check/utils';
import HealthCheckListCategory from 'ee/amazon_q_settings/components/health_check/health_check_list_category.vue';
import HealthCheckListProbe from 'ee/amazon_q_settings/components/health_check/health_check_list_probe.vue';

import { MOCK_AMAZON_Q_PASS_RESULT } from './mock_data';

describe('Health Check List Category', () => {
  let wrapper;

  const defaultProps = {
    category: probesByCategory(MOCK_AMAZON_Q_PASS_RESULT.steps)[0],
  };

  const findAllHealthCheckProbes = () => wrapper.findAllComponents(HealthCheckListProbe);

  const createComponent = () => {
    wrapper = shallowMountExtended(HealthCheckListCategory, {
      propsData: {
        ...defaultProps,
      },
    });
  };

  describe('template', () => {
    beforeEach(() => {
      createComponent();
    });

    it('renders the category title', () => {
      expect(wrapper.findByText(defaultProps.category.title).exists()).toBe(true);
    });

    it('renders the category description', () => {
      expect(wrapper.findByText(defaultProps.category.description).exists()).toBe(true);
    });

    it('renders a probe item for each probe in the category', () => {
      expect(findAllHealthCheckProbes().wrappers.map((w) => w.props('probe'))).toStrictEqual(
        defaultProps.category.probes,
      );
    });
  });
});
