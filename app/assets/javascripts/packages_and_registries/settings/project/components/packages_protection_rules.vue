<script>
import {
  GlAlert,
  GlButton,
  GlCard,
  GlTable,
  GlLoadingIcon,
  GlKeysetPagination,
  GlModal,
  GlModalDirective,
  GlTooltipDirective,
  GlFormSelect,
  GlSprintf,
} from '@gitlab/ui';
import { getPackageTypeLabel } from '~/packages_and_registries/package_registry/utils';
import { s__, __ } from '~/locale';
import graphMutationDeleteProtectionRule from '~/packages_and_registries/settings/project/graphql/mutations/delete_packages_protection_rule.mutation.graphql';
import graphMutationUpdateProtectionRule from '~/packages_and_registries/settings/project/graphql/mutations/update_packages_protection_rule.mutation.graphql';
import graphQueryProtectionRules from '~/packages_and_registries/settings/project/graphql/queries/get_packages_protection_rules.query.graphql';
import PackagesProtectionRuleForm from '~/packages_and_registries/settings/project/components/packages_protection_rule_form.vue';
import SettingsBlock from '~/packages_and_registries/shared/components/settings_block.vue';

const PAGINATION_DEFAULT_PER_PAGE = 10;

const I18N_PUSH_PROTECTED_UP_TO_ACCESS_LEVEL = s__(
  'PackageRegistry|Push protected up to access level',
);

export default {
  components: {
    SettingsBlock,
    GlButton,
    GlCard,
    GlAlert,
    GlTable,
    GlLoadingIcon,
    PackagesProtectionRuleForm,
    GlKeysetPagination,
    GlModal,
    GlFormSelect,
    GlSprintf,
  },
  directives: {
    GlModal: GlModalDirective,
    GlTooltip: GlTooltipDirective,
  },
  inject: ['projectPath'],
  i18n: {
    settingBlockTitle: s__('PackageRegistry|Protected packages'),
    settingBlockDescription: s__(
      'PackageRegistry|When a package is protected then only certain user roles are able to update and delete the protected package. This helps to avoid tampering with the package.',
    ),
    protectionRuleDeletionConfirmModal: {
      title: s__('PackageRegistry|Delete package protection rule?'),
      descriptionWarning: s__(
        'PackageRegistry|You are about to delete the package protection rule for %{packageNamePattern}.',
      ),
      descriptionConsequence: s__(
        'PackageRegistry|Users with at least the Developer role for this project will be able to publish, edit, and delete packages with this package name.',
      ),
    },
    pushProtectedUpToAccessLevel: I18N_PUSH_PROTECTED_UP_TO_ACCESS_LEVEL,
  },
  apollo: {
    protectionRulesQueryPayload: {
      query: graphQueryProtectionRules,
      variables() {
        return {
          projectPath: this.projectPath,
          ...this.protectionRulesQueryPaginationParams,
        };
      },
      update(data) {
        return data.project?.packagesProtectionRules ?? this.protectionRulesQueryPayload;
      },
      error(error) {
        this.alertErrorMessage = error.message;
      },
    },
  },
  fields: [
    {
      key: 'col_1_package_name_pattern',
      label: s__('PackageRegistry|Name pattern'),
      tdClass: '!gl-align-middle',
    },
    {
      key: 'col_2_package_type',
      label: s__('PackageRegistry|Type'),
      tdClass: '!gl-align-middle',
    },
    {
      key: 'col_3_push_protected_up_to_access_level',
      label: I18N_PUSH_PROTECTED_UP_TO_ACCESS_LEVEL,
      tdClass: '!gl-align-middle',
    },
    {
      key: 'col_4_actions',
      label: __('Actions'),
      thClass: 'gl-text-right',
      tdClass: '!gl-align-middle gl-text-right',
    },
  ],
  modal: { id: 'delete-protection-rule-confirmation-modal' },
  data() {
    return {
      packageProtectionRules: [],
      protectionRuleFormVisibility: false,
      protectionRulesQueryPayload: { nodes: [], pageInfo: {} },
      protectionRulesQueryPaginationParams: { first: PAGINATION_DEFAULT_PER_PAGE },
      protectionRuleMutationInProgress: false,
      protectionRuleMutationItem: null,
      alertErrorMessage: '',
    };
  },
  computed: {
    tableItems() {
      return this.protectionRulesQueryPayloadNodes.map((protectionRule) => {
        return {
          id: protectionRule.id,
          pushProtectedUpToAccessLevel: protectionRule.pushProtectedUpToAccessLevel,
          col_1_package_name_pattern: protectionRule.packageNamePattern,
          col_2_package_type: getPackageTypeLabel(protectionRule.packageType),
        };
      });
    },
    protectionRulesQueryPageInfo() {
      return this.protectionRulesQueryPayload.pageInfo;
    },
    protectionRulesQueryPayloadNodes() {
      return this.protectionRulesQueryPayload.nodes;
    },
    isProtectionRulesQueryPayloadLoading() {
      return this.$apollo.queries.protectionRulesQueryPayload.loading;
    },
    isAddProtectionRuleButtonDisabled() {
      return this.protectionRuleFormVisibility;
    },
    modalActionPrimary() {
      return {
        text: s__('PackageRegistry|Delete package protection rule'),
        attributes: {
          variant: 'danger',
        },
      };
    },
    modalActionCancel() {
      return {
        text: __('Cancel'),
      };
    },
    pushProtectedUpToAccessLevelOptions() {
      return [
        { value: 'DEVELOPER', text: __('Developer') },
        { value: 'MAINTAINER', text: __('Maintainer') },
        { value: 'OWNER', text: __('Owner') },
      ];
    },
  },
  methods: {
    showProtectionRuleForm() {
      this.protectionRuleFormVisibility = true;
    },
    hideProtectionRuleForm() {
      this.protectionRuleFormVisibility = false;
    },
    refetchProtectionRules() {
      this.$apollo.queries.protectionRulesQueryPayload.refetch();
      this.hideProtectionRuleForm();
    },
    onNextPage() {
      this.protectionRulesQueryPaginationParams = {
        after: this.protectionRulesQueryPageInfo.endCursor,
        first: PAGINATION_DEFAULT_PER_PAGE,
      };
    },
    onPrevPage() {
      this.protectionRulesQueryPaginationParams = {
        before: this.protectionRulesQueryPageInfo.startCursor,
        last: PAGINATION_DEFAULT_PER_PAGE,
      };
    },
    showProtectionRuleDeletionConfirmModal(protectionRule) {
      this.protectionRuleMutationItem = protectionRule;
    },
    deleteProtectionRule(protectionRule) {
      this.clearAlertMessage();

      this.protectionRuleMutationInProgress = true;

      return this.$apollo
        .mutate({
          mutation: graphMutationDeleteProtectionRule,
          variables: { input: { id: protectionRule.id } },
        })
        .then(({ data }) => {
          const [errorMessage] = data?.deletePackagesProtectionRule?.errors ?? [];
          if (errorMessage) {
            this.alertErrorMessage = errorMessage;
            return;
          }
          this.refetchProtectionRules();
          this.$toast.show(s__('PackageRegistry|Package protection rule deleted.'));
        })
        .catch((error) => {
          this.alertErrorMessage = error.message;
        })
        .finally(() => {
          this.resetProtectionRuleMutation();
        });
    },
    updateProtectionRule(protectionRule) {
      this.clearAlertMessage();

      this.protectionRuleMutationItem = protectionRule;
      this.protectionRuleMutationInProgress = true;

      return this.$apollo
        .mutate({
          mutation: graphMutationUpdateProtectionRule,
          variables: {
            input: {
              id: protectionRule.id,
              pushProtectedUpToAccessLevel: protectionRule.pushProtectedUpToAccessLevel,
            },
          },
        })
        .then(({ data }) => {
          const [errorMessage] = data?.updatePackagesProtectionRule?.errors ?? [];
          if (errorMessage) {
            this.alertErrorMessage = errorMessage;
          }

          this.$toast.show(s__('PackageRegistry|Package protection rule updated.'));
        })
        .catch((error) => {
          this.alertErrorMessage = error.message;
        })
        .finally(() => {
          this.resetProtectionRuleMutation();
        });
    },
    clearAlertMessage() {
      this.alertErrorMessage = '';
    },
    resetProtectionRuleMutation() {
      this.protectionRuleMutationItem = null;
      this.protectionRuleMutationInProgress = false;
    },
    isProtectionRulePushProtectedUpToAccessLevelFormSelectDisabled(item) {
      return this.isProtectionRuleMutationInProgress(item);
    },
    isProtectionRuleDeleteButtonDisabled(item) {
      return this.isProtectionRuleMutationInProgress(item);
    },
    isProtectionRuleMutationInProgress(item) {
      return this.protectionRuleMutationItem === item && this.protectionRuleMutationInProgress;
    },
  },
};
</script>

<template>
  <settings-block>
    <template #title>{{ $options.i18n.settingBlockTitle }}</template>

    <template #description>
      {{ $options.i18n.settingBlockDescription }}
    </template>

    <template #default>
      <gl-card
        class="gl-new-card"
        header-class="gl-new-card-header"
        body-class="gl-new-card-body gl-px-0"
      >
        <template #header>
          <div class="gl-new-card-title-wrapper gl-justify-content-space-between">
            <h3 class="gl-new-card-title">{{ $options.i18n.settingBlockTitle }}</h3>
            <div class="gl-new-card-actions">
              <gl-button
                size="small"
                :disabled="isAddProtectionRuleButtonDisabled"
                @click="showProtectionRuleForm"
              >
                {{ s__('PackageRegistry|Add protection rule') }}
              </gl-button>
            </div>
          </div>
        </template>

        <template #default>
          <packages-protection-rule-form
            v-if="protectionRuleFormVisibility"
            @cancel="hideProtectionRuleForm"
            @submit="refetchProtectionRules"
          />

          <gl-alert
            v-if="alertErrorMessage"
            class="gl-mb-5"
            variant="danger"
            @dismiss="clearAlertMessage"
          >
            {{ alertErrorMessage }}
          </gl-alert>

          <gl-table
            :items="tableItems"
            :fields="$options.fields"
            show-empty
            stacked="md"
            :aria-label="$options.i18n.settingBlockTitle"
            :busy="isProtectionRulesQueryPayloadLoading"
          >
            <template #table-busy>
              <gl-loading-icon size="sm" class="gl-my-5" />
            </template>

            <template #cell(col_3_push_protected_up_to_access_level)="{ item }">
              <gl-form-select
                v-model="item.pushProtectedUpToAccessLevel"
                class="gl-max-w-34"
                required
                :aria-label="$options.i18n.pushProtectedUpToAccessLevel"
                :options="pushProtectedUpToAccessLevelOptions"
                :disabled="isProtectionRulePushProtectedUpToAccessLevelFormSelectDisabled(item)"
                @change="updateProtectionRule(item)"
              />
            </template>

            <template #cell(col_4_actions)="{ item }">
              <gl-button
                v-gl-tooltip
                v-gl-modal="$options.modal.id"
                category="tertiary"
                icon="remove"
                :title="__('Delete')"
                :aria-label="__('Delete')"
                :disabled="isProtectionRuleDeleteButtonDisabled(item)"
                @click="showProtectionRuleDeletionConfirmModal(item)"
              />
            </template>
          </gl-table>

          <div class="gl-display-flex gl-justify-content-center">
            <gl-keyset-pagination
              v-bind="protectionRulesQueryPageInfo"
              class="gl-mb-3"
              @prev="onPrevPage"
              @next="onNextPage"
            />
          </div>
        </template>
      </gl-card>

      <gl-modal
        v-if="protectionRuleMutationItem"
        :modal-id="$options.modal.id"
        size="sm"
        :title="$options.i18n.protectionRuleDeletionConfirmModal.title"
        :action-primary="modalActionPrimary"
        :action-cancel="modalActionCancel"
        @primary="deleteProtectionRule(protectionRuleMutationItem)"
      >
        <p>
          <gl-sprintf
            :message="$options.i18n.protectionRuleDeletionConfirmModal.descriptionWarning"
          >
            <template #packageNamePattern>
              <strong>{{ protectionRuleMutationItem.col_1_package_name_pattern }}</strong>
            </template>
          </gl-sprintf>
        </p>
        <p>{{ $options.i18n.protectionRuleDeletionConfirmModal.descriptionConsequence }}</p>
      </gl-modal>
    </template>
  </settings-block>
</template>
