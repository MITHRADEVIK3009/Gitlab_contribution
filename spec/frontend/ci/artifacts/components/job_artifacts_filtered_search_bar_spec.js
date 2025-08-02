import { shallowMount } from '@vue/test-utils';
import { GlFilteredSearch } from '@gitlab/ui';
import JobArtifactsFilteredSearchBar from '~/ci/artifacts/components/job_artifacts_filtered_search_bar.vue';
import { TOKEN_TYPE_REFNAME } from '~/ci/artifacts/constants';

describe('JobArtifactFilteredSearchBar', () => {
  let wrapper;

  const createComponent = () => {
    wrapper = shallowMount(JobArtifactsFilteredSearchBar, {
      provide: {
        projectPath: 'project/path',
      },
    });
  };

  const findFilteredSearch = () => wrapper.findComponent(GlFilteredSearch);

  it('renders the GlFilteredSearch with the correct props', () => {
    createComponent();

    expect(findFilteredSearch().exists()).toBe(true);
    expect(findFilteredSearch().props()).toMatchObject({
      placeholder: 'Filter results',
      termsAsTokens: true,
      searchTextOptionLabel: 'Search for this text',
      availableTokens: JobArtifactsFilteredSearchBar.tokens,
    });
  });

  describe('formatFilters()', () => {
    beforeEach(() => {
      createComponent();
    });

    it('formats ref name filter correctly', async () => {
      await findFilteredSearch.vm.$emit('input', [
        {
          type: TOKEN_TYPE_REFNAME,
          value: { data: 'main' },
        },
      ]);

      expect(wrapper.vm.formatFilters(wrapper.vm.filtersArray)).toEqual({
        refName: 'main',
      });
    });

    it('ignores filters without value.data', async () => {
      await findFilteredSearch.vm.$emit('input', [
        {
          type: TOKEN_TYPE_REFNAME,
          value: {},
        },
      ]);

      expect(wrapper.vm.formatFilters(wrapper.vm.filtersArray)).toEqual({});
    });
  });

  describe('submitSearch()', () => {
    beforeEach(() => {
      createComponent();
    });

    it('emits formatted filters on submit', async () => {
      await findFilteredSearch.vm.$emit('update:modelValue', [
        { type: 'ref', value: { data: 'main' } },
      ]);

      await findFilteredSearch().vm.$emit('submit');

      expect(wrapper.emitted('update')).toEqual([[{ refName: 'main' }]]);
    });
  });

  describe('clearSearch()', () => {
    beforeEach(() => {
      createComponent();
    });

    it('clears filters and emits clear event', async () => {
      await findFilteredSearch.vm.$emit('input', [
        {
          type: TOKEN_TYPE_REFNAME,
          value: { data: 'dev' },
        },
      ]);

      await findFilteredSearch.vm.$emit('clear'); //
      await findFilteredSearch().vm.$emit('clear');

      expect(wrapper.vm.filtersArray).toEqual([]);
      expect(wrapper.emitted('clear')).toEqual([[false]]);
    });
  });
});
