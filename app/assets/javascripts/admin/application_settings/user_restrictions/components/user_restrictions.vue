<script>
import { GlFormCheckbox, GlFormGroup, GlSprintf, GlLink, GlButton, GlPopover } from '@gitlab/ui';
import { helpPagePath } from '~/helpers/help_page_helper';
import glFeatureFlagMixin from '~/vue_shared/mixins/gl_feature_flags_mixin';

export default {
  name: 'UserRestrictions',
  components: {
    GlFormCheckbox,
    GlFormGroup,
    GlSprintf,
    GlLink,
    GlButton,
    GlPopover,
  },
  mixins: [glFeatureFlagMixin()],

  inject: ['fields'],

  data() {
    return {
      updatingDisabled: this.fields.updatingNameDisabled,
      canCreateGroup: this.fields.canCreateGroup,
      userDefaultsToPrivateProfile: this.fields.userDefaultsToPrivateProfile,
      makeProfilePrivate: this.fields.makeProfilePrivate,
      allowAccountDeletion: this.fields.allowAccountDeletion,
      userDefaultsToPrivateProfileDisabled: false,
    };
  },

  computed: {
    helpPage() {
      return helpPagePath('administration/settings/account_and_limit_settings.md', {
        anchor: 'set-profiles-of-new-users-to-private-by-default',
      });
    },

    shouldRenderUpdatingName() {
      return this.glFeatures.disableNameUpdateForUsers;
    },

    shouldRenderDisableDeletingAccount() {
      return this.glFeatures.disableDeletingAccountForUsers;
    },

    shouldRenderDisablePrivateProfiles() {
      return this.glFeatures.disallowPrivateProfiles && this.glFeatures.disablePrivateProfiles;
    },
  },

  mounted() {
    if (this.makeProfilePrivate.value === 'false') {
      this.userDefaultsToPrivateProfileDisabled = true;
    }
  },

  methods: {
    toggleDefaultPrivateProfile(makeProfilePrivate) {
      if (!makeProfilePrivate) {
        this.userDefaultsToPrivateProfile.value = false;
      }
      this.userDefaultsToPrivateProfileDisabled = !makeProfilePrivate;
    },
  },
};
</script>

<template>
  <gl-form-group>
    <label class="label-bold">{{ __('User restrictions') }}</label>

    <template v-if="shouldRenderUpdatingName">
      <input :name="updatingDisabled.name" type="hidden" value="0" />
      <gl-form-checkbox v-model="updatingDisabled.value" :name="updatingDisabled.name">
        {{ __('Prevent users from changing their profile name') }}
      </gl-form-checkbox>
    </template>

    <input :name="canCreateGroup.name" type="hidden" value="0" />
    <gl-form-checkbox
      :id="canCreateGroup.id"
      v-model="canCreateGroup.value"
      :name="canCreateGroup.name"
    >
      {{ __('Allow new users to create top-level groups') }}
    </gl-form-checkbox>

    <span class="position-relative gl-pr-6 gl-display-inline-flex">
      <input :name="userDefaultsToPrivateProfile.name" type="hidden" value="0" />
      <gl-form-checkbox
        :id="userDefaultsToPrivateProfile.id"
        v-model="userDefaultsToPrivateProfile.value"
        :name="userDefaultsToPrivateProfile.name"
        :disabled="userDefaultsToPrivateProfileDisabled"
      >
        {{ __("Make new users' profiles private by default") }}
      </gl-form-checkbox>
      <template v-if="userDefaultsToPrivateProfileDisabled">
        <gl-button
          id="user-defaults-to-private-checkbox"
          icon="lock"
          :aria-label="__('Lock')"
          class="btn-default-tertiary gl-absolute gl-top-3 gl-right-0 gl-translate-y-n50 gl-p-1! gl-bg-transparent! gl-cursor-default!"
        />
        <gl-popover
          target="user-defaults-to-private-checkbox"
          placement="top"
          :show-close-button="true"
          :title="__('Setting locked')"
        >
          <gl-sprintf
            :message="
              __(
                'The option to make profiles private has been disabled. Profiles are required to be public in this instance, and cannot be set to private by default. %{link}',
              )
            "
          >
            <template #link>
              <gl-link :href="helpPage" class="gl-font-sm">{{ __('Learn more') }}</gl-link>
            </template>
          </gl-sprintf>
        </gl-popover>
      </template>
    </span>

    <template v-if="shouldRenderDisablePrivateProfiles">
      <input :name="makeProfilePrivate.name" type="hidden" value="0" />
      <gl-form-checkbox
        :id="makeProfilePrivate.id"
        v-model="makeProfilePrivate.value"
        :name="makeProfilePrivate.name"
        @change="toggleDefaultPrivateProfile"
      >
        {{ __('Allow users to make their profiles private') }}
      </gl-form-checkbox>
    </template>

    <template v-if="shouldRenderDisableDeletingAccount">
      <input :name="allowAccountDeletion.name" type="hidden" value="0" />
      <gl-form-checkbox
        :id="allowAccountDeletion.id"
        v-model="allowAccountDeletion.value"
        :name="allowAccountDeletion.name"
      >
        {{ s__('ApplicationSettings|Allows users to delete their own accounts') }}
      </gl-form-checkbox>
    </template>
  </gl-form-group>
</template>
