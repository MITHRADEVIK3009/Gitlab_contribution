import { GlFilteredSearchTokenSegment } from '@gitlab/ui';
import { mount } from '@vue/test-utils';
import MockAdapter from 'axios-mock-adapter';
import Vue, { nextTick } from 'vue';
import VueApollo from 'vue-apollo';
import createMockApollo from 'helpers/mock_apollo_helper';
import waitForPromises from 'helpers/wait_for_promises';
import { createAlert } from '~/alert';
import axios from '~/lib/utils/axios_utils';

import projectAutocompleteQuery from '~/graphql_shared/queries/projects_autocomplete.query.graphql';
import projectToken from '~/vue_shared/components/filtered_search_bar/tokens/project_token.vue';
import BaseToken from '~/vue_shared/components/filtered_search_bar/tokens/base_token.vue';

import { mockProjectToken, mockProjects, mockProjectResponse } from '../mock_data';

Vue.use(VueApollo);

jest.mock('~/alert');
const defaultStubs = {
  Portal: true,
  GlFilteredSearchSuggestionList: {
    template: '<div></div>',
    methods: {
      getValue: () => '=',
    },
  },
};

const projectsQueryHandler = jest.fn().mockResolvedValue(mockProjectResponse);
const mockApollo = createMockApollo([[projectAutocompleteQuery, projectsQueryHandler]]);

function createComponent(options = {}) {
  const {
    config = mockProjectToken,
    value = { data: '' },
    active = false,
    stubs = defaultStubs,
    data = {},
    listeners = {},
  } = options;

  return mount(projectToken, {
    apolloProvider: mockApollo,
    propsData: {
      config,
      value,
      active,
      cursorPosition: 'start',
    },
    provide: {
      portalName: 'fake target',
      alignSuggestions: function fakeAlignSuggestions() {},
      suggestionsListClass: () => 'custom-class',
      termsAsTokens: () => false,
    },
    data() {
      return { ...data };
    },
    stubs,
    listeners,
  });
}

describe('ProjectToken', () => {
  let mock;
  let wrapper;

  const findBaseToken = () => wrapper.findComponent(BaseToken);

  beforeEach(() => {
    mock = new MockAdapter(axios);
  });

  afterEach(() => {
    mock.restore();
  });

  describe('methods', () => {
    describe('fetchProjectsBySearchTerm', () => {
      const triggerFetchProjects = (searchTerm = null) => {
        findBaseToken().vm.$emit('fetch-suggestions', searchTerm);
        return waitForPromises();
      };

      beforeEach(() => {
        wrapper = createComponent({
          config: {
            fetchProjects: jest.fn().mockResolvedValue(new Promise(() => {})),
          },
        });
      });

      it('sets loading state', async () => {
        await nextTick();

        expect(findBaseToken().props('suggestionsLoading')).toBe(true);
      });

      describe('when request is successful', () => {
        const searchTerm = 'coverage';

        beforeEach(() => {
          wrapper = createComponent({
            config: {
              fetchProjects: jest.fn().mockResolvedValue(mockProjectResponse),
            },
          });
          triggerFetchProjects(searchTerm);
        });

        it('calls `fetchProjects` with provided searchTerm param', () => {
          expect(findBaseToken().props('config').fetchProjects).toHaveBeenCalledWith(searchTerm);
        });

        it('sets response to `projects` when request is successful', () => {
          expect(findBaseToken().props('suggestions')).toEqual(mockProjects);
        });

        it('sets `loading` to false when request completes', () => {
          expect(findBaseToken().props('suggestionsLoading')).toBe(false);
        });
      });

      describe('when request fails', () => {
        beforeEach(() => {
          wrapper = createComponent({
            config: {
              fetchProjects: jest.fn().mockRejectedValue({}),
            },
          });
          return triggerFetchProjects();
        });

        it('calls `createAlert`', () => {
          expect(createAlert).toHaveBeenCalledWith({
            message: 'There was a problem fetching projects.',
          });
        });

        it('sets `loading` to false when request completes', () => {
          expect(findBaseToken().props('suggestionsLoading')).toBe(false);
        });
      });
    });
  });

  describe('template', () => {
    const activateSuggestionsList = async () => {
      const tokenSegments = wrapper.findAllComponents(GlFilteredSearchTokenSegment);
      const suggestionsSegment = tokenSegments.at(2);
      suggestionsSegment.vm.$emit('activate');
      await nextTick();
    };

    it('renders base-token component', () => {
      wrapper = createComponent({
        ...mockProjectToken,
        config: {
          fetchProjects: jest.fn().mockResolvedValue(new Promise(() => {})),
        },
        value: { data: mockProjects[0].fullPath },
        data: { users: mockProjects },
      });
      activateSuggestionsList();
      const baseTokenEl = findBaseToken();

      expect(baseTokenEl.props()).toMatchObject({
        getActiveTokenValue: baseTokenEl.props('getActiveTokenValue'),
      });
    });

    it('renders token item when value is selected', async () => {
      wrapper = createComponent({
        config: {
          fetchProjects: jest.fn().mockResolvedValue(mockProjectResponse),
        },
        value: { data: mockProjects[0].fullPath },
        data: { users: mockProjects },
      });

      await nextTick();

      activateSuggestionsList();
      const tokenSegments = wrapper.findAllComponents(GlFilteredSearchTokenSegment);
      expect(tokenSegments).toHaveLength(3); //
      const tokenValue = tokenSegments.at(2);
      expect(tokenValue.text()).toBe('gitlab-duo/test');
    });
  });
});
