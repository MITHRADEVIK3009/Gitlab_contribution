import { GlCollapse, GlLoadingIcon } from '@gitlab/ui';
import Vue, { nextTick } from 'vue';
import VueApollo from 'vue-apollo';

import { shallowMountExtended } from 'helpers/vue_test_utils_helper';
import waitForPromises from 'helpers/wait_for_promises';
import HealthCheckList from 'ee/amazon_q_settings/components/health_check/health_check_list.vue';
import HealthCheckListCategory from 'ee/usage_quotas/code_suggestions/components/health_check_list_category.vue';
import HealthCheckListLoader from 'ee/usage_quotas/code_suggestions/components/health_check_list_loader.vue';
import { probesByCategory } from 'ee/amazon_q_settings/components/health_check/utils';
import { fetchHealthCheck } from 'ee/amazon_q_settings/components/health_check/mock_api';

import {
  MOCK_AMAZON_Q_ERROR_RESULT,
  MOCK_AMAZON_Q_FAIL_RESULT,
  MOCK_AMAZON_Q_PASS_RESULT,
} from './mock_data';

Vue.use(VueApollo);

jest.mock('ee/amazon_q_settings/components/health_check/mock_api');

describe('HealthCheckList', () => {
  let wrapper;

  const findGlCollapse = () => wrapper.findComponent(GlCollapse);
  const findHealthCheckIcon = () => wrapper.findByTestId('health-check-icon');
  const findHealthCheckTitle = () => wrapper.findByTestId('health-check-title');
  const findRunHealthCheckButton = () => wrapper.findByTestId('run-health-check-button');
  const findHealthCheckExpandButton = () => wrapper.findByTestId('health-check-expand-button');
  const findHealthCheckExpandText = () => wrapper.findByTestId('health-check-expand-text');
  const findHealthCheckFooterLoader = () => wrapper.findComponent(GlLoadingIcon);
  const findHealthCheckFooterText = () => wrapper.findByTestId('health-check-footer-text');
  const findHealthCheckListLoader = () => wrapper.findComponent(HealthCheckListLoader);
  const findHealthCheckResults = () => wrapper.findByTestId('health-check-results');
  const findAllHealthCheckProbeCategories = () =>
    wrapper.findAllComponents(HealthCheckListCategory);

  const createComponent = ({ response, isLoading = false } = {}) => {
    if (isLoading) {
      // Create a promise that won't resolve to keep component in loading state
      fetchHealthCheck.mockImplementation(() => new Promise(() => {}));
    } else {
      fetchHealthCheck.mockResolvedValue(response);
    }

    wrapper = shallowMountExtended(HealthCheckList);
  };

  afterEach(() => {
    jest.clearAllMocks();
  });

  describe('when collapse is not expanded', () => {
    describe('default', () => {
      beforeEach(() => {
        createComponent();
      });

      it('renders with the collapse not expanded', () => {
        expect(findGlCollapse().props('visible')).toBe(false);
      });

      it('renders expand button as collapsed', () => {
        expect(findHealthCheckExpandButton().props('icon')).toBe('chevron-right');
        expect(findHealthCheckExpandButton().attributes('aria-label')).toBe('Show results');
      });
    });

    describe('loading state', () => {
      beforeEach(() => {
        createComponent({ isLoading: true });
      });

      it('renders health check icon as status-health', () => {
        expect(findHealthCheckIcon().props('name')).toBe('status-health');
      });

      it('renders health check title as Updating...', () => {
        expect(findHealthCheckTitle().text()).toBe('Updating...');
      });

      it('disables run health check button', () => {
        expect(findRunHealthCheckButton().attributes().disabled).toBe('true');
        expect(findRunHealthCheckButton().props('loading')).toBe(true);
      });

      it('renders expand button text as Tests are running', () => {
        expect(findHealthCheckExpandText().text()).toBe('Tests are running');
      });
    });

    describe.each`
      description        | response                      | icon                     | title                                             | expandText
      ${'success state'} | ${MOCK_AMAZON_Q_PASS_RESULT}  | ${'check-circle-filled'} | ${'No health problems detected'}                  | ${'Amazon Q should be operational.'}
      ${'failure state'} | ${MOCK_AMAZON_Q_FAIL_RESULT}  | ${'error'}               | ${'Problems detected with setup'}                 | ${'Amazon Q is not operational. Resolve the issues and try again.'}
      ${'error state'}   | ${MOCK_AMAZON_Q_ERROR_RESULT} | ${'warning'}             | ${'Problems detected while running health check'} | ${'Amazon Q is not operational. Try running the health check again.'}
    `('$description', ({ response, icon, title, expandText }) => {
      beforeEach(async () => {
        createComponent({ response });
        await waitForPromises();
      });

      afterEach(() => {
        jest.clearAllMocks();
      });

      it(`renders health check icon as ${icon}`, () => {
        expect(findHealthCheckIcon().props('name')).toBe(icon);
      });

      it(`renders health check title as ${title}`, () => {
        expect(findHealthCheckTitle().text()).toBe(title);
      });

      it(`renders expand button text as ${expandText}`, () => {
        expect(findHealthCheckExpandText().text()).toBe(expandText);
      });

      it('does not disable run health check button', () => {
        expect(findRunHealthCheckButton().attributes().disabled).toBeUndefined();
        expect(findRunHealthCheckButton().props('loading')).toBe(false);
      });
    });
  });

  describe('when collapse is expanded', () => {
    describe('default', () => {
      beforeEach(() => {
        createComponent();
        findHealthCheckExpandButton().vm.$emit('click');
      });

      it('renders with the collapse as expanded', () => {
        expect(findGlCollapse().props('visible')).toBe(true);
      });

      it('renders expand button as expanded', () => {
        expect(findHealthCheckExpandButton().props('icon')).toBe('chevron-down');
        expect(findHealthCheckExpandButton().attributes('aria-label')).toBe('Hide results');
      });
    });

    describe('loading state', () => {
      beforeEach(() => {
        createComponent({ isLoading: true });
        findHealthCheckExpandButton().vm.$emit('click');
      });

      it('renders health check icon as status-health', () => {
        expect(findHealthCheckIcon().props('name')).toBe('status-health');
      });

      it('renders health check title as Updating...', () => {
        expect(findHealthCheckTitle().text()).toBe('Updating...');
      });

      it('disables run health check button', () => {
        expect(findRunHealthCheckButton().attributes().disabled).toBe('true');
        expect(findRunHealthCheckButton().props('loading')).toBe(true);
      });

      it('renders expand button text as Tests are running', () => {
        expect(findHealthCheckExpandText().text()).toBe('Tests are running');
      });

      it('renders health check list loader', () => {
        expect(findHealthCheckListLoader().exists()).toBe(true);
        expect(findHealthCheckResults().exists()).toBe(false);
      });

      it('render the footer as a loading icon', () => {
        expect(findHealthCheckFooterLoader().exists()).toBe(true);
        expect(findHealthCheckFooterText().exists()).toBe(false);
      });
    });

    describe.each`
      description        | response                      | icon                     | title                                             | expandText        | footerText
      ${'success state'} | ${MOCK_AMAZON_Q_PASS_RESULT}  | ${'check-circle-filled'} | ${'No health problems detected'}                  | ${'Hide results'} | ${'Amazon Q should be operational.'}
      ${'error state'}   | ${MOCK_AMAZON_Q_ERROR_RESULT} | ${'warning'}             | ${'Problems detected while running health check'} | ${'Hide results'} | ${'Amazon Q is not operational. Try running the health check again.'}
      ${'fail state'}    | ${MOCK_AMAZON_Q_FAIL_RESULT}  | ${'error'}               | ${'Problems detected with setup'}                 | ${'Hide results'} | ${'Amazon Q is not operational. Resolve the issues and try again.'}
    `('$description', ({ response, icon, title, expandText, footerText }) => {
      beforeEach(async () => {
        createComponent({ response });
        findHealthCheckExpandButton().vm.$emit('click');
        await waitForPromises();
      });

      it(`renders health check icon as ${icon}`, () => {
        expect(findHealthCheckIcon().props('name')).toBe(icon);
      });

      it(`renders health check title as ${title}`, () => {
        expect(findHealthCheckTitle().text()).toBe(title);
      });

      it(`renders expand button text as ${expandText}`, () => {
        expect(findHealthCheckExpandText().text()).toBe(expandText);
      });

      it('does not disable run health check button', () => {
        expect(findRunHealthCheckButton().attributes().disabled).toBeUndefined();
        expect(findRunHealthCheckButton().props('loading')).toBe(false);
      });

      it('renders health check results', () => {
        expect(findHealthCheckListLoader().exists()).toBe(false);
        expect(findHealthCheckResults().exists()).toBe(true);
      });

      it(`render the footer as a ${footerText}`, () => {
        expect(findHealthCheckFooterLoader().exists()).toBe(false);
        expect(findHealthCheckFooterText().text()).toBe(footerText);
      });
    });
  });

  describe('health check categories', () => {
    const probeResults = MOCK_AMAZON_Q_PASS_RESULT.steps;
    const categories = probesByCategory(probeResults);

    beforeEach(async () => {
      createComponent({ response: MOCK_AMAZON_Q_PASS_RESULT });
      findHealthCheckExpandButton().vm.$emit('click');
      await waitForPromises();
    });

    it('renders each health check category', () => {
      expect(
        findAllHealthCheckProbeCategories().wrappers.map((w) => w.props('category')),
      ).toStrictEqual(categories);
    });
  });

  describe('onMount', () => {
    beforeEach(() => {
      fetchHealthCheck.mockReset();
      createComponent();
    });

    it('fetches health check immediately', () => {
      expect(fetchHealthCheck).toHaveBeenCalled();
    });

    it('renders with the collapse not expanded', () => {
      expect(findGlCollapse().props('visible')).toBe(false);
    });
  });

  describe('onExpandToggle', () => {
    describe('when collapse is not expanded', () => {
      beforeEach(() => {
        createComponent();
      });

      it('properly expands collapse after click', async () => {
        expect(findGlCollapse().props('visible')).toBe(false);
        expect(findHealthCheckExpandButton().props('icon')).toBe('chevron-right');
        expect(findHealthCheckExpandButton().attributes('aria-label')).toBe('Show results');

        findHealthCheckExpandButton().vm.$emit('click');
        await nextTick();

        expect(findGlCollapse().props('visible')).toBe(true);
        expect(findHealthCheckExpandButton().props('icon')).toBe('chevron-down');
        expect(findHealthCheckExpandButton().attributes('aria-label')).toBe('Hide results');
      });
    });

    describe('when collapse is expanded', () => {
      beforeEach(() => {
        createComponent();
        findHealthCheckExpandButton().vm.$emit('click');
      });

      it('properly collapses collapse after click', async () => {
        expect(findGlCollapse().props('visible')).toBe(true);
        expect(findHealthCheckExpandButton().props('icon')).toBe('chevron-down');
        expect(findHealthCheckExpandButton().attributes('aria-label')).toBe('Hide results');

        findHealthCheckExpandButton().vm.$emit('click');
        await nextTick();

        expect(findGlCollapse().props('visible')).toBe(false);
        expect(findHealthCheckExpandButton().props('icon')).toBe('chevron-right');
        expect(findHealthCheckExpandButton().attributes('aria-label')).toBe('Show results');
      });
    });
  });

  describe('onRunHealthCheck', () => {
    beforeEach(async () => {
      createComponent({ response: MOCK_AMAZON_Q_PASS_RESULT });
      await waitForPromises();

      fetchHealthCheck.mockClear();
    });

    it('when button clicked, API is called and loading state is set', async () => {
      expect(findHealthCheckTitle().text()).toBe('No health problems detected');
      expect(fetchHealthCheck).not.toHaveBeenCalled();

      findRunHealthCheckButton().vm.$emit('click');
      await nextTick();

      expect(findHealthCheckTitle().text()).toBe('Updating...');
      expect(fetchHealthCheck).toHaveBeenCalledTimes(1);
    });
  });

  describe('downloadReport', () => {
    beforeEach(() => {
      createComponent();
      return waitForPromises();
    });

    it('renders the download button and is enabled when not loading', () => {
      const button = wrapper.findByTestId('download-report-button');

      expect(button.exists()).toBe(true); // Check if the button is present
      expect(button.attributes().disabled).toBeUndefined(); // Button should be enabled
    });

    it('disables the download button when loading', async () => {
      // Simulate running the health check, which should set isLoading to true
      findRunHealthCheckButton().vm.$emit('click');
      await nextTick(); // Ensure reactivity updates the DOM

      const button = wrapper.findByTestId('download-report-button');

      expect(button.exists()).toBe(true); // Check if the button is present
      expect(button.attributes().disabled).toBe('true'); // Button should be disabled with value "true"
    });
  });
});
