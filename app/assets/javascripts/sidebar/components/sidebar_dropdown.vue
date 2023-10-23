<script>
import {
  GlDisclosureDropdown,
  GlDisclosureDropdownItem,
  GlDisclosureDropdownGroup,
  GlIcon,
  GlSearchBoxByType,
  GlLoadingIcon,
} from '@gitlab/ui';
import { kebabCase, snakeCase } from 'lodash';
import {
  TYPE_EPIC,
  TYPE_ISSUE,
  TYPE_MERGE_REQUEST,
  WORKSPACE_GROUP,
  WORKSPACE_PROJECT,
} from '~/issues/constants';
import { __ } from '~/locale';
import {
  defaultEpicSort,
  dropdowni18nText,
  epicIidPattern,
  IssuableAttributeState,
  IssuableAttributeType,
  IssuableAttributeTypeKeyMap,
  LocalizedIssuableAttributeType,
  noAttributeId,
} from 'ee_else_ce/sidebar/constants';
import { issuableAttributesQueries } from 'ee_else_ce/sidebar/queries/constants';
import { createAlert } from '~/alert';
import { PathIdSeparator } from '~/related_issues/constants';

export default {
  noAttributeId,
  i18n: {
    expired: __('(expired)'),
  },
  components: {
    GlDisclosureDropdown,
    GlDisclosureDropdownItem,
    GlDisclosureDropdownGroup,
    GlIcon,
    GlSearchBoxByType,
    GlLoadingIcon,
  },
  inject: {
    issuableAttributesQueries: {
      default: issuableAttributesQueries,
    },
    issuableAttributesState: {
      default: IssuableAttributeState,
    },
    widgetTitleText: {
      default: {
        [IssuableAttributeType.Milestone]: __('Milestone'),
        expired: __('(expired)'),
        none: __('None'),
      },
    },
  },
  props: {
    attrWorkspacePath: {
      required: true,
      type: String,
    },
    currentAttribute: {
      type: Object,
      required: false,
      default: () => ({}),
    },
    issuableAttribute: {
      type: String,
      required: true,
    },
    issuableType: {
      type: String,
      required: true,
      validator(value) {
        return [TYPE_ISSUE, TYPE_MERGE_REQUEST].includes(value);
      },
    },
    workspaceType: {
      type: String,
      required: false,
      default: WORKSPACE_PROJECT,
      validator(value) {
        return [WORKSPACE_GROUP, WORKSPACE_PROJECT].includes(value);
      },
    },
  },
  data() {
    return {
      attributesList: [],
      searchTerm: '',
      skipQuery: false,
    };
  },
  apollo: {
    attributesList: {
      query() {
        const { list } = this.issuableAttributeQuery;
        const { query } = list[this.issuableType];
        return query[this.workspaceType] || query;
      },
      variables() {
        if (!this.isEpic) {
          return {
            fullPath: this.attrWorkspacePath,
            title: this.searchTerm,
            state: this.issuableAttributesState[this.issuableAttribute],
          };
        }

        const variables = {
          fullPath: this.attrWorkspacePath,
          state: this.issuableAttributesState[this.issuableAttribute],
          sort: defaultEpicSort,
        };

        if (epicIidPattern.test(this.searchTerm)) {
          const matches = this.searchTerm.match(epicIidPattern);
          variables.iidStartsWith = matches.groups.iid;
        } else if (this.searchTerm !== '') {
          variables.in = 'TITLE';
          variables.title = this.searchTerm;
        }

        return variables;
      },
      update: (data) => data?.workspace?.attributes?.nodes ?? [],
      error(error) {
        createAlert({ message: this.i18n.listFetchError, captureError: true, error });
      },
      skip() {
        if (
          this.isEpic &&
          this.searchTerm.startsWith(PathIdSeparator.Epic) &&
          this.searchTerm.length < 2
        ) {
          return true;
        }
        return this.skipQuery;
      },
      debounce: 250,
    },
  },
  computed: {
    attributeTypeTitle() {
      return this.widgetTitleText[this.issuableAttribute];
    },
    dropdownText() {
      return this.currentAttribute ? this.currentAttribute?.title : this.attributeTypeTitle;
    },
    emptyPropsList() {
      return this.attributesList.length === 0;
    },
    i18n() {
      const localizedAttribute =
        LocalizedIssuableAttributeType[IssuableAttributeTypeKeyMap[this.issuableAttribute]];
      return dropdowni18nText(localizedAttribute, this.issuableType);
    },
    isEpic() {
      // MV to EE https://gitlab.com/gitlab-org/gitlab/-/issues/345311
      return this.issuableAttribute === TYPE_EPIC;
    },
    issuableAttributeQuery() {
      return this.issuableAttributesQueries[this.issuableAttribute];
    },
    formatIssuableAttribute() {
      return {
        kebab: kebabCase(this.issuableAttribute),
        snake: snakeCase(this.issuableAttribute),
      };
    },
  },
  methods: {
    isAttributeChecked(attributeId) {
      return (
        attributeId === this.currentAttribute?.id || (!this.currentAttribute?.id && !attributeId)
      );
    },
    isAttributeOverdue(attribute) {
      return this.issuableAttribute === IssuableAttributeType.Milestone
        ? attribute?.expired
        : false;
    },
    handleShow() {
      this.skipQuery = false;
    },
    handleSearch(searchTerm) {
      this.searchTerm = searchTerm;
    },
    updateAttribute(attribute) {
      this.$emit('change', attribute);
    },
  },
};
</script>

<template>
  <gl-disclosure-dropdown
    block
    :header-text="i18n.assignAttribute"
    start-opened
    toggle-class="gl-m-0"
    :toggle-text="dropdownText"
    :no-results-text="i18n.noAttributesFound"
    @select="updateAttribute"
    @shown="handleShow"
  >
    <gl-disclosure-dropdown-group :bordered="true" border-position="bottom">
      <gl-search-box-by-type ref="search" v-model="searchTerm" :placeholder="__('Search')" />

      <gl-disclosure-dropdown-item
        :data-testid="`no-${formatIssuableAttribute.kebab}-item`"
        @action="$emit('change', { id: $options.noAttributeId })"
      >
        <template #list-item>
          <span class="gl-display-flex gl-flex-direction-row">
            <gl-icon
              :class="[
                'gl-flex-shrink-0',
                { 'gl-visibility-hidden': !isAttributeChecked($options.noAttributeId) },
              ]"
              :aria-hidden="!isAttributeChecked($options.noAttributeId)"
              name="check"
            />
            <span class="gl-pl-2">{{ i18n.noAttribute }}</span>
          </span>
        </template>
      </gl-disclosure-dropdown-item>
    </gl-disclosure-dropdown-group>
    <gl-loading-icon
      v-if="$apollo.queries.attributesList.loading"
      size="sm"
      class="gl-py-4"
      data-testid="loading-icon-dropdown"
    />
    <gl-disclosure-dropdown-group v-else>
      <span v-if="emptyPropsList" class="gl-display-flex gl-flex-direction-row">
        {{ i18n.noAttributesFound }}
      </span>
      <slot
        v-else
        name="list"
        :attributes-list="attributesList"
        :is-attribute-checked="isAttributeChecked"
        :update-attribute="updateAttribute"
      >
        <gl-disclosure-dropdown-item
          v-for="attrItem in attributesList"
          :key="attrItem.id"
          :data-testid="`${formatIssuableAttribute.kebab}-items`"
          @action="updateAttribute(attrItem)"
        >
          <template #list-item>
            <span class="gl-display-flex gl-flex-direction-row">
              <gl-icon
                :class="[
                  'gl-flex-shrink-0',
                  { 'gl-visibility-hidden': !isAttributeChecked(attrItem.id) },
                ]"
                :aria-hidden="!isAttributeChecked(attrItem.id)"
                name="check"
              />
              <span class="gl-pl-2"
                >{{ attrItem.title }}
                <template v-if="isAttributeOverdue(attrItem)">{{
                  $options.i18n.expired
                }}</template></span
              >
            </span>
          </template>
        </gl-disclosure-dropdown-item>
      </slot>
    </gl-disclosure-dropdown-group>
  </gl-disclosure-dropdown>
</template>
