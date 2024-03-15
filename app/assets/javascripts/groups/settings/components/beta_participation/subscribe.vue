<script>
import { GlForm, GlLink, GlFormGroup, GlFormCheckbox, GlButton } from '@gitlab/ui';

// TODO: I18n, style remove
export default {
  name: 'BetaProgramSubscribeForm',
  components: {
    GlForm,
    GlLink,
    GlFormGroup,
    GlFormCheckbox,
    GlButton,
  },
  data() {
    return {
      agreeMarketing: true,
      agreeUsageDataAnalytics: true,
      loading: false,
    }
  },
  methods: {
    async subscribeWrapper() {
      this.loading = true
      await this.$emit('submit')
      this.loading = false
    },
  },
}
</script>

<template>
  <div>
    <div class="settings-sticky-header">
      <div class="settings-sticky-header-inner">
        <h5 class="settings-sticky-header-inner">
          GitLab Beta program participation
        </h5>
      </div>
    </div>

    <p class="gl-text-secondary">
      Join this group to GitLab Beta program to have a chance to try brand new Experimental/Beta functionality and contribute with feedback.
      <gl-link href="https://handbook.gitlab.com/handbook/marketing/developer-relations/community-programs/gitlab-beta/">Learn more.</gl-link>
    </p>

    <gl-form @submit.prevent="subscribeWrapper">
      <gl-form-group class="gl-mb-0">
        <gl-button
          :disabled="loading"
          category="primary"
          variant="confirm"
          name="commit"
          type="submit"
        >
          Join group to GitLab Beta program
        </gl-button>
        <p class="gl-text-secondary">
          By doing this you're accepting the
          <gl-link href="#" class="gl-pl-1">GitLab Testing Agreement</gl-link>.
        </p>
      </gl-form-group>

      <gl-form-group class="gl-mb-0">
        <gl-form-checkbox v-model="agreeMarketing">
          I agree that GitLab may contact me via email and telephone about its product, services and events.
          <div class="gl-text-secondary">
            You may opt-out at any time by unsubscribing in emails or visiting our
            <gl-link href="#" class="gl-pl-1">communication preference center</gl-link>.
          </div>
        </gl-form-checkbox>
      </gl-form-group>

      <gl-form-group>
        <gl-form-checkbox v-model="agreeUsageDataAnalytics">
          Allow collection of identifiable <gl-link href="#" class="gl-pl-1">Product Usage Data</gl-link>.
          <p class="gl-text-secondary">
            Enabling this setting allows GitLab to reattribute product usage metrics users in order to provide them with more personalized content related to product features.
          </p>
        </gl-form-checkbox>
      </gl-form-group>
    </gl-form>
  </div>
</template>
