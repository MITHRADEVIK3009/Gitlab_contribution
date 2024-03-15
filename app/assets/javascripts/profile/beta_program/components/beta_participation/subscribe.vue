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
    <p class="gl-text-secondary">
      Beta participants have a chance to try brand new Experimental/Beta functionality and contribute with feedback.
      <gl-link href="#">Learn more.</gl-link>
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
          Join GitLab Beta program
        </gl-button>
        <p class="gl-text-secondary">
          By becoming beta participant you're accepting the
          <gl-link href="#" class="gl-pl-1">GitLab Testing Agreement</gl-link>
        </p>
      </gl-form-group>

      <gl-form-group class="gl-mb-0">
        <gl-form-checkbox v-model="agreeMarketing">
          I agree that GitLab may contact me via email and telephone about its product, services and events.
          <div class="gl-text-secondary">
            You may opt-out at any time by unsubscribing in emails or visiting our
            <gl-link href="#" class="gl-pl-1">communication preference center</gl-link>
          </div>
        </gl-form-checkbox>
      </gl-form-group>

      <gl-form-group>
        <gl-form-checkbox v-model="agreeUsageDataAnalytics">
          I agree to allow GitLab to collect identifiable <gl-link href="#" class="gl-pl-1">Product Usage Data</gl-link> for the purposes of receiving more personalized and relevant content related to product features.
        </gl-form-checkbox>
      </gl-form-group>
    </gl-form>
  </div>
</template>
