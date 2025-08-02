import { GlFilteredSearchSuggestion } from '@gitlab/ui';
import { nextTick } from 'vue';
import { shallowMount } from '@vue/test-utils';
import JobArtifactsRefnameToken from '~/ci/artifacts/tokens/job_artifacts_refname_token.vue';
import BaseToken from '~/vue_shared/components/filtered_search_bar/tokens/base_token.vue';
import { createAlert } from '~/alert';
import getJobArtifactRefnameQuery from '~/ci/artifacts/tokens/get_job_artifact_refname.query.graphql';
import waitForPromises from 'helpers/wait_for_promises';

jest.mock('~/alert');

const mockApolloQuery = jest.fn();

const createComponent = (options = {}) => {
  return shallowMount(JobArtifactsRefnameToken, {
    propsData: {
      active: true,
      config: {},
      value: { data: '' },
      ...options.propsData,
    },
    provide: {
      projectPath: 'my/test/project',
      filteredSearchSuggestionListInstance: {
        register: jest.fn(),
        unregister: jest.fn(),
      },
    },
    mocks: {
      $apollo: {
        query: mockApolloQuery,
      },
    },
    stubs: {
      BaseToken,
      GlFilteredSearchSuggestion,
    },
    ...options,
  });
};

describe('JobArtifactsRefToken', () => {
  let wrapper;

  const findBaseToken = () => wrapper.findComponent(BaseToken);

  const triggerFetch = () => {
    findBaseToken().vm.$emit('fetch-suggestions');
    return waitForPromises();
  };

  beforeEach(() => {
    jest.clearAllMocks();
  });

  it('calls GraphQL query when fetchRefs is triggered', async () => {
    mockApolloQuery.mockResolvedValue({
      data: {
        project: {
          jobs: {
            nodes: [
              { refName: 'main' },
              { refName: 'feature-x' },
              { refName: 'main' }, // duplicated on purpose
            ],
          },
        },
      },
    });

    wrapper = createComponent();
    await triggerFetch();

    expect(mockApolloQuery).toHaveBeenCalledWith({
      query: getJobArtifactRefnameQuery,
      variables: {
        projectPath: 'my/test/project',
        refName: '',
      },
    });

    expect(wrapper.vm.refs).toEqual(['feature-x', 'main']);
    expect(findBaseToken().props('suggestions')).toEqual(['feature-x', 'main']);
  });

  it('sets loading to true during fetch and false afterwards', async () => {
    let resolveQuery;
    const promise = new Promise((resolve) => {
      resolveQuery = resolve;
    });

    mockApolloQuery.mockReturnValue(promise);
    wrapper = createComponent();

    const fetch = triggerFetch();

    expect(wrapper.vm.loading).toBe(true);
    resolveQuery({ data: { project: { jobs: { nodes: [] } } } });
    await fetch;

    expect(wrapper.vm.loading).toBe(false);
  });

  it('shows alert when fetch fails', async () => {
    mockApolloQuery.mockRejectedValue(new Error('GraphQL error'));

    wrapper = createComponent();
    await triggerFetch();

    expect(createAlert).toHaveBeenCalledWith({
      message: 'There was a problem fetching ref names.',
    });
    expect(wrapper.vm.loading).toBe(false);
  });

  it('passes correct props to BaseToken', () => {
    wrapper = createComponent();

    expect(findBaseToken().props()).toMatchObject({
      active: true,
      config: {},
      value: { data: '' },
      defaultSuggestions: [],
      suggestions: [],
      suggestionsLoading: false,
      getActiveTokenValue: wrapper.vm.getActiveRef,
      valueIdentifier: wrapper.vm.getRefValue,
    });
  });

  it('renders suggestions list correctly', async () => {
    wrapper = createComponent();

    // Instead of setData, assign directly
    wrapper.vm.refs = ['main', 'dev'];
    await nextTick();

    const suggestionComponents = wrapper.findAllComponents(GlFilteredSearchSuggestion);
    expect(suggestionComponents).toHaveLength(2);
    expect(suggestionComponents.at(0).text()).toBe('main');
    expect(suggestionComponents.at(1).text()).toBe('dev');
  });
});
