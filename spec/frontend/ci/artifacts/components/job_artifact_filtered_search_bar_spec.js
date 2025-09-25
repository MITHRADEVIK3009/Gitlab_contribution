import { shallowMount } from '@vue/test-utils';
import JobArtifactFilteredSearchBar from '~/ci/artifacts/components/job_artifact_filtered_search_bar.vue';

describe('JobArtifactFilteredSearchBar simple test', () => {
  let wrapper;

  beforeEach(() => {
    wrapper = shallowMount(JobArtifactFilteredSearchBar, {
      provide: {
        projectPath: 'gitlab-org/gitlab',
      },
    });
  });

  it('On submit filter is present', async () => {
    wrapper.vm.filtersArray = [
      {
        type: 'pipelineIid',
        value: { data: '1001' },
      },
    ];

    await wrapper.vm.submitSearch();

    expect(wrapper.emitted('update')).toHaveLength(1);
  });
});
