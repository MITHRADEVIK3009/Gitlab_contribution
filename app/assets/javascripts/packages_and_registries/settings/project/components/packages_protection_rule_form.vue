<script>
import {
  GlAlert,
  GlButton,
  GlFormGroup,
  GlForm,
  GlFormInput,
  GlFormSelect,
  GlSprintf,
} from '@gitlab/ui';
import HelpPageLink from '~/vue_shared/components/help_page_link/help_page_link.vue';
import createPackagesProtectionRuleMutation from '~/packages_and_registries/settings/project/graphql/mutations/create_packages_protection_rule.mutation.graphql';
import { s__, __ } from '~/locale';

const GRAPHQL_ACCESS_LEVEL_VALUE_MAINTAINER = 'MAINTAINER';
const GRAPHQL_ACCESS_LEVEL_VALUE_DEVELOPER = 'DEVELOPER';
const GRAPHQL_ACCESS_LEVEL_VALUE_OWNER = 'OWNER';

export default {
  components: {
    GlButton,
    GlFormInput,
    GlFormSelect,
    GlFormGroup,
    GlAlert,
    GlForm,
    GlSprintf,
    HelpPageLink,
  },
  inject: ['projectPath'],
  i18n: {
    packageNamePatternInputHelpText: s__(
      'PackageRegistry|%{linkStart}Wildcards%{linkEnd} such as `@my-scope/my-package-*` are supported.',
    ),
    protectionRulesSavedErrorMessage: s__(
      'PackageRegistry|Something went wrong while saving the package protection rule.',
    ),
  },
  data() {
    return {
      protectionRuleFormData: {
        packageNamePattern: '',
        packageType: 'NPM',
        pushProtectedUpToAccessLevel: GRAPHQL_ACCESS_LEVEL_VALUE_DEVELOPER,
      },
      protectionRuleMutationInProgress: false,
      alertErrorMessage: '',
    };
  },
  computed: {
    showLoadingIcon() {
      return this.protectionRuleMutationInProgress;
    },
    isEmptyPackageName() {
      return !this.protectionRuleFormData.packageNamePattern;
    },
    isSubmitButtonDisabled() {
      return this.isEmptyPackageName || this.showLoadingIcon;
    },
    isFieldDisabled() {
      return this.showLoadingIcon;
    },
    createProtectionRuleMutationInput() {
      return {
        projectPath: this.projectPath,
        packageNamePattern: this.protectionRuleFormData.packageNamePattern,
        packageType: this.protectionRuleFormData.packageType,
        pushProtectedUpToAccessLevel: this.protectionRuleFormData.pushProtectedUpToAccessLevel,
      };
    },
    packageTypeOptions() {
      return [{ value: 'NPM', text: s__('PackageRegistry|Npm') }];
    },
    pushProtectedUpToAccessLevelOptions() {
      return [
        { value: GRAPHQL_ACCESS_LEVEL_VALUE_DEVELOPER, text: __('Developer') },
        { value: GRAPHQL_ACCESS_LEVEL_VALUE_MAINTAINER, text: __('Maintainer') },
        { value: GRAPHQL_ACCESS_LEVEL_VALUE_OWNER, text: __('Owner') },
      ];
    },
  },
  methods: {
    submit() {
      this.clearAlertErrorMessage();

      this.protectionRuleMutationInProgress = true;
      return this.$apollo
        .mutate({
          mutation: createPackagesProtectionRuleMutation,
          variables: {
            input: this.createProtectionRuleMutationInput,
          },
        })
        .then(({ data }) => {
          const [errorMessage] = data?.createPackagesProtectionRule?.errors ?? [];
          if (errorMessage) {
            this.alertErrorMessage = errorMessage;
            return;
          }

          this.$emit('submit', data.createPackagesProtectionRule.packageProtectionRule);
        })
        .catch(() => {
          this.alertErrorMessage = this.$options.i18n.protectionRulesSavedErrorMessage;
        })
        .finally(() => {
          this.protectionRuleMutationInProgress = false;
        });
    },
    clearAlertErrorMessage() {
      this.alertErrorMessage = null;
    },
    cancelForm() {
      this.clearAlertErrorMessage();
      this.$emit('cancel');
    },
  },
};
</script>

<template>
  <div class="gl-new-card-add-form gl-m-3">
    <gl-form @submit.prevent="submit" @reset="cancelForm">
      <gl-alert
        v-if="alertErrorMessage"
        class="gl-mb-5"
        variant="danger"
        @dismiss="clearAlertErrorMessage"
      >
        {{ alertErrorMessage }}
      </gl-alert>

      <gl-form-group
        :label="s__('PackageRegistry|Name pattern')"
        label-for="input-package-name-pattern"
      >
        <gl-form-input
          id="input-package-name-pattern"
          v-model.trim="protectionRuleFormData.packageNamePattern"
          type="text"
          required
          :disabled="isFieldDisabled"
        />
        <template #description>
          <gl-sprintf :message="$options.i18n.packageNamePatternInputHelpText">
            <template #link="{ content }">
              <help-page-link
                href="user/packages/package_registry/package_protection_rules.md"
                target="_blank"
                >{{ content }}</help-page-link
              >
            </template>
          </gl-sprintf>
        </template>
      </gl-form-group>

      <gl-form-group
        :label="s__('PackageRegistry|Type')"
        label-for="input-package-type"
        :disabled="isFieldDisabled"
      >
        <gl-form-select
          id="input-package-type"
          v-model="protectionRuleFormData.packageType"
          :disabled="isFieldDisabled"
          :options="packageTypeOptions"
          required
        />
      </gl-form-group>

      <gl-form-group
        :label="s__('PackageRegistry|Push protected up to access level')"
        label-for="input-push-protected-up-to-access-level"
        :disabled="isFieldDisabled"
      >
        <gl-form-select
          id="input-push-protected-up-to-access-level"
          v-model="protectionRuleFormData.pushProtectedUpToAccessLevel"
          :options="pushProtectedUpToAccessLevelOptions"
          :disabled="isFieldDisabled"
          required
        />
      </gl-form-group>

      <div class="gl-display-flex gl-justify-content-start">
        <gl-button
          variant="confirm"
          type="submit"
          :disabled="isSubmitButtonDisabled"
          :loading="showLoadingIcon"
          >{{ s__('PackageRegistry|Add rule') }}</gl-button
        >
        <gl-button class="gl-ml-3" type="reset">{{ __('Cancel') }}</gl-button>
      </div>
    </gl-form>
  </div>
</template>
