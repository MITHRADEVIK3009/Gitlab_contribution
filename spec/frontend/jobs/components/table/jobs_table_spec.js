import { GlTable } from '@gitlab/ui';
import { mount } from '@vue/test-utils';
import { extendedWrapper } from 'helpers/vue_test_utils_helper';
import JobsTable from '~/jobs/components/table/jobs_table.vue';
import CiBadgeLink from '~/vue_shared/components/ci_badge_link.vue';
import { DEFAULT_FIELDS_ADMIN } from '~/jobs/components/table/constants';
import { mockJobsNodes, mockAllJobsNodes } from '../../mock_data';

describe('Jobs Table', () => {
  let wrapper;

  const findTable = () => wrapper.findComponent(GlTable);
  const findCiBadgeLink = () => wrapper.findComponent(CiBadgeLink);
  const findTableRows = () => wrapper.findAllByTestId('jobs-table-row');
  const findJobStage = () => wrapper.findByTestId('job-stage-name');
  const findJobName = () => wrapper.findByTestId('job-name');
  const findJobProject = () => wrapper.findByTestId('job-project');
  const findJobRunner = () => wrapper.findByTestId('job-runner');
  const findAllCoverageJobs = () => wrapper.findAllByTestId('job-coverage');

  const createComponent = ({ props = {}, admin = false } = {}) => {
    wrapper = extendedWrapper(
      mount(JobsTable, {
        provide: {
          admin,
        },
        propsData: {
          ...props,
        },
      }),
    );
  };

  beforeEach(() => {
    createComponent({ props: { jobs: mockJobsNodes } });
  });

  afterEach(() => {
    wrapper.destroy();
  });

  it('displays the jobs table', () => {
    expect(findTable().exists()).toBe(true);
  });

  it('displays correct number of job rows', () => {
    expect(findTableRows()).toHaveLength(mockJobsNodes.length);
  });

  it('displays job status', () => {
    expect(findCiBadgeLink().exists()).toBe(true);
  });

  it('displays the job stage and name', () => {
    const firstJob = mockJobsNodes[0];

    expect(findJobStage().text()).toBe(firstJob.stage.name);
    expect(findJobName().text()).toBe(firstJob.name);
  });

  it('displays the coverage for only jobs that have coverage', () => {
    const jobsThatHaveCoverage = mockJobsNodes.filter((job) => job.coverage !== null);

    jobsThatHaveCoverage.forEach((job, index) => {
      expect(findAllCoverageJobs().at(index).text()).toBe(`${job.coverage}%`);
    });
    expect(findAllCoverageJobs()).toHaveLength(jobsThatHaveCoverage.length);
  });

  it('hides the job runner', () => {
    expect(findJobRunner().exists()).toBe(false);
  });

  it('hiddes the job runner', () => {
    expect(findJobProject().exists()).toBe(false);
  });

  describe('admin mode', () => {
    const firstJob = mockAllJobsNodes[0];

    beforeEach(() => {
      createComponent({
        props: { jobs: mockAllJobsNodes, tableFields: DEFAULT_FIELDS_ADMIN },
        admin: true,
      });
    });

    it('displays the job runner', () => {
      expect(findJobRunner().exists()).toBe(true);
    });

    it('displays the job project', () => {
      expect(findJobProject().exists()).toBe(true);
      expect(findJobProject().attributes('href')).toBe(firstJob.pipeline.project.webUrl);
      expect(findJobProject().text()).toContain(firstJob.pipeline.project.fullPath);
    });
  });
});
