import { shallowMount } from '@vue/test-utils';
import { nextTick } from 'vue';
import waitForPromises from 'helpers/wait_for_promises';
import JobArtifactPipelineIidToken from '~/ci/artifacts/tokens/job_artifact_pipeline_iid_token.vue';
import { createAlert } from '~/alert';
import { mockPipelines } from '../mock_data';

jest.mock('~/alert', () => ({
  createAlert: jest.fn(),
}));

describe('JobArtifactPipelineIidToken', () => {
  let wrapper;

  const mockApollo = {
    query: jest.fn(),
  };

  const defaultProps = {
    active: true,
    config: {},
    value: {},
  };

  const provide = {
    projectPath: 'some/project/path',
  };

  beforeEach(() => {
    jest.clearAllMocks();
    wrapper = shallowMount(JobArtifactPipelineIidToken, {
      propsData: defaultProps,
      provide,
      mocks: {
        $apollo: mockApollo,
      },
    });
  });

  it('fetches pipelines and updates suggestions correctly', async () => {
    mockApollo.query.mockResolvedValue({
      data: {
        project: {
          jobs: {
            nodes: mockPipelines.map((pipeline) => ({
              pipeline,
            })),
          },
        },
      },
    });

    await wrapper.vm.fetchPipelines();
    await nextTick();

    expect(wrapper.vm.loading).toBe(true);
    expect(mockApollo.query).toHaveBeenCalledTimes(1);
    expect(wrapper.vm.pipelines).toHaveLength(mockPipelines.length);
    expect(wrapper.vm.pipelines.map((p) => p.iid)).toEqual(['100', '101', '102']);
  });

  it('handles errors during fetchPipelines by showing alert', async () => {
    mockApollo.query.mockRejectedValue(new Error('Network error'));

    await wrapper.vm.fetchPipelines();
    await waitForPromises();
    await nextTick();

    expect(createAlert).toHaveBeenCalledWith({
      message: 'There was a problem fetching pipelines.',
    });
    expect(wrapper.vm.loading).toBe(false);
  });

  it('getPipelineValue returns pipeline iid', () => {
    const pipeline = { iid: '123' };
    expect(wrapper.vm.getPipelineValue(pipeline)).toBe('123');
  });

  it('getActivePipeline returns correct pipeline by matching iid string', () => {
    const pipelines = [{ iid: '1' }, { iid: '2' }, { iid: '3' }];
    const searchValue = '"2"';

    const activePipeline = wrapper.vm.getActivePipeline(pipelines, searchValue);
    expect(activePipeline).toEqual(pipelines[1]);
  });
});
