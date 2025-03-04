import { GlIcon } from '@gitlab/ui';
import { shallowMountExtended } from 'helpers/vue_test_utils_helper';
import HealthCheckListProbe from 'ee/amazon_q_settings/components/health_check/health_check_list_probe.vue';
import { probesByCategory } from 'ee/amazon_q_settings/components/health_check/utils';

import { MOCK_AMAZON_Q_PASS_RESULT } from './mock_data';

describe('Health Check List Probe', () => {
  let wrapper;

  const MOCK_SUCCESS_PROBE = probesByCategory(MOCK_AMAZON_Q_PASS_RESULT.steps)[0].probes[0];

  const defaultProps = {
    probe: MOCK_SUCCESS_PROBE,
  };

  const findHealthCheckProbe = () => wrapper.findByTestId('health-check-probe');
  const findHealthCheckIcon = () => wrapper.findComponent(GlIcon);

  const createComponent = ({ props } = {}) => {
    wrapper = shallowMountExtended(HealthCheckListProbe, {
      propsData: {
        ...defaultProps,
        ...props,
      },
    });
  };

  describe('template', () => {
    describe.each`
      description        | probe                 | icon                                            | css
      ${'success probe'} | ${MOCK_SUCCESS_PROBE} | ${{ name: 'check-circle', variant: 'success' }} | ${'gl-bg-green-50 gl-text-green-700'}
    `('$description', ({ probe, icon, css }) => {
      beforeEach(() => {
        createComponent({ probe });
      });

      it(`renders probe icon as ${icon.name} and ${icon.variant}`, () => {
        expect(findHealthCheckIcon().props()).toStrictEqual(expect.objectContaining(icon));
      });

      it(`renders probe css as ${css}`, () => {
        const BASE_CSS = 'gl-my-3 gl-rounded-small gl-px-3 gl-py-2';
        expect(findHealthCheckProbe().classes().join(' ')).toBe(`${BASE_CSS} ${css}`);
      });

      it(`renders probe message as ${probe.message}`, () => {
        expect(wrapper.findByText(probe.message).exists()).toBe(true);
      });
    });
  });
});
