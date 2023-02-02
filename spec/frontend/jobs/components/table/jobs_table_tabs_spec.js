import { GlTab } from '@gitlab/ui';
import { mount } from '@vue/test-utils';
import { trimText } from 'helpers/text_helper';
import { extendedWrapper } from 'helpers/vue_test_utils_helper';
import JobsTableTabs from '~/jobs/components/table/jobs_table_tabs.vue';
import CancelJobs from '~/pages/admin/jobs/index/components/cancel_jobs.vue';
import { statuses } from '../../mock_data';

describe('Jobs Table Tabs', () => {
  let wrapper;

  const defaultProps = {
    allJobsCount: 286,
    finishedJobsCount: 283,
    pendingJobsCount: 2,
    runningJobsCount: 1,
    loading: false,
  };

  const findAllTab = () => wrapper.findByTestId('jobs-all-tab');
  const findPendingTab = () => wrapper.findByTestId('jobs-pending-tab');
  const findRunningTab = () => wrapper.findByTestId('jobs-running-tab');
  const findFinishedTab = () => wrapper.findByTestId('jobs-finished-tab');
  const findCancelJobsButton = () => wrapper.findAllComponents(CancelJobs);

  const triggerTabChange = (index) => wrapper.findAllComponents(GlTab).at(index).vm.$emit('click');

  const createComponent = ({ props = defaultProps, admin = false } = {}) => {
    wrapper = extendedWrapper(
      mount(JobsTableTabs, {
        provide: {
          admin,
          jobStatuses: {
            ...statuses,
          },
        },
        propsData: {
          ...props,
        },
      }),
    );
  };

  beforeEach(() => {
    createComponent();
  });

  it('displays All tab with count', () => {
    expect(trimText(findAllTab().text())).toBe(`All ${defaultProps.allJobsCount}`);
  });

  it('displays Finished tab with no count', () => {
    expect(findFinishedTab().text()).toBe('Finished');
  });

  it('does not display Running and Pending tab', () => {
    expect(findRunningTab().exists()).toBe(false);
    expect(findPendingTab().exists()).toBe(false);
  });

  it.each`
    tabIndex | expectedScope
    ${0}     | ${null}
    ${1}     | ${[statuses.success, statuses.failed, statuses.canceled]}
  `('emits fetchJobsByStatus with $expectedScope on tab change', ({ tabIndex, expectedScope }) => {
    triggerTabChange(tabIndex);

    expect(wrapper.emitted()).toEqual({ fetchJobsByStatus: [[expectedScope]] });
  });

  describe('admin mode', () => {
    beforeEach(() => {
      const adminProps = defaultProps;
      adminProps.showStopAllJobsButton = true;

      createComponent({ props: adminProps, admin: true });
    });

    it('displays All tab with count', () => {
      expect(trimText(findAllTab().text())).toBe(`All ${defaultProps.allJobsCount}`);
    });

    it('displays Finished tab with count', () => {
      expect(trimText(findFinishedTab().text())).toBe(`Finished ${defaultProps.finishedJobsCount}`);
    });

    it('displays Pending tab with count', () => {
      expect(trimText(findPendingTab().text())).toBe(`Pending ${defaultProps.pendingJobsCount}`);
    });

    it('displays Running tab with count', () => {
      expect(trimText(findRunningTab().text())).toBe(`Running ${defaultProps.runningJobsCount}`);
    });

    it.each`
      tabIndex | expectedScope
      ${0}     | ${null}
      ${1}     | ${[statuses.pending]}
      ${2}     | ${[statuses.running]}
      ${3}     | ${[statuses.success, statuses.failed, statuses.canceled]}
    `(
      'emits fetchJobsByStatus with $expectedScope on tab change',
      ({ tabIndex, expectedScope }) => {
        triggerTabChange(tabIndex);

        expect(wrapper.emitted()).toEqual({ fetchJobsByStatus: [[expectedScope]] });
      },
    );

    it('displays cancel all jobs button', () => {
      expect(findCancelJobsButton().exists()).toBe(true);
    });
  });
});
