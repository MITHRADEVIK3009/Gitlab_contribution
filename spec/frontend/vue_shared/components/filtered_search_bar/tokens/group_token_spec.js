import { GlFilteredSearchTokenSegment } from '@gitlab/ui';
import { mount } from '@vue/test-utils';
import MockAdapter from 'axios-mock-adapter';
import Vue, { nextTick } from 'vue';
import VueApollo from 'vue-apollo';
import createMockApollo from 'helpers/mock_apollo_helper';
import waitForPromises from 'helpers/wait_for_promises';
import { createAlert } from '~/alert';
import axios from '~/lib/utils/axios_utils';

import groupAutocompleteQuery from '~/graphql_shared/queries/groups_autocomplete.query.graphql';
import searchGroupsQuery from '~/boards/graphql/sub_groups.query.graphql';
import groupToken from '~/vue_shared/components/filtered_search_bar/tokens/group_token.vue';
import BaseToken from '~/vue_shared/components/filtered_search_bar/tokens/base_token.vue';

import { mockGroupToken, mockGroups, mockGroupResponse } from '../mock_data';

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

const GroupsQueryHandler = jest.fn().mockResolvedValue(mockGroupResponse);
const mockApollo = createMockApollo([
  [groupAutocompleteQuery, GroupsQueryHandler],
  [searchGroupsQuery, GroupsQueryHandler],
]);

function createComponent(options = {}) {
  const {
    config = mockGroupToken,
    value = { data: '' },
    active = false,
    stubs = defaultStubs,
    data = {},
    listeners = {},
  } = options;

  return mount(groupToken, {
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

describe('GroupToken', () => {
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
    describe('fetchGroupsBySearchTerm', () => {
      const triggerFetchGroups = (searchTerm = null) => {
        findBaseToken().vm.$emit('fetch-suggestions', searchTerm);
        return waitForPromises();
      };

      beforeEach(() => {
        wrapper = createComponent({
          config: {
            fetchGroups: jest.fn().mockResolvedValue(new Promise(() => {})),
          },
        });
      });

      it('sets loading state', async () => {
        await nextTick();

        expect(findBaseToken().props('suggestionsLoading')).toBe(true);
      });

      describe('when request is successful', () => {
        const searchTerm = 'box';

        beforeEach(() => {
          wrapper = createComponent({
            config: {
              fetchGroups: jest.fn().mockResolvedValue(mockGroupResponse),
            },
          });
          return triggerFetchGroups(searchTerm);
        });

        it('calls `fetchGroups` with provided searchTerm param', () => {
          expect(findBaseToken().props('config').fetchGroups).toHaveBeenCalledWith(searchTerm);
        });

        it('sets response to `Groups` when request is successful', () => {
          expect(findBaseToken().props('suggestions')).toEqual(mockGroups);
        });
      });

      describe('when request fails', () => {
        beforeEach(() => {
          wrapper = createComponent({
            config: {
              fetchGroups: jest.fn().mockRejectedValue({}),
            },
          });
          return triggerFetchGroups();
        });

        it('calls `createAlert`', () => {
          expect(createAlert).toHaveBeenCalledWith({
            message: 'There was a problem fetching groups.',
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
        ...mockGroupToken,
        config: {
          fetchGroups: jest.fn().mockResolvedValue(new Promise(() => {})),
        },
        value: { data: mockGroups[0].fullPath },
        data: { users: mockGroups },
      });
      activateSuggestionsList();
      const baseTokenEl = findBaseToken();

      expect(baseTokenEl.props()).toMatchObject({
        // valueIdentifier: expect.any(Function),
        getActiveTokenValue: baseTokenEl.props('getActiveTokenValue'),
      });
    });

    it('renders token item when value is selected', async () => {
      wrapper = createComponent({
        ...mockGroupToken,
        config: {
          fetchProjects: jest.fn().mockResolvedValue(mockGroupResponse),
        },
        value: { data: mockGroups[0].fullPath },
        data: { users: mockGroups },
      });

      await nextTick();

      activateSuggestionsList();
      const tokenSegments = wrapper.findAllComponents(GlFilteredSearchTokenSegment);
      expect(tokenSegments).toHaveLength(3); //
      const tokenValue = tokenSegments.at(2);
      expect(tokenValue.text()).toBe('toolbox/drawer/box');
    });
  });
});
