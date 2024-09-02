<script>
import { GlAlert, GlSprintf } from '@gitlab/ui';
import { __, sprintf } from '~/locale';
import { randomHash } from '~/lib/utils/random_hash';
import SigningTokenField from './signing_token_field.vue';

const NO_TOKEN_STATE = 'no-token-state';
const REGENERATED_TOKEN_STATE = 'regenerated-token-state';
const EXISTING_TOKEN_STATE = 'existing-token-state';
const NEW_TOKEN_STATE = 'new-token-state';

export default {
  name: 'SigningTokenApp',
  components: {
    GlAlert,
    GlSprintf,
    SigningTokenField,
  },
  props: {
    initializeSigningToken: {
      type: Boolean,
      required: false,
      default: false,
    },
    existingSigningToken: {
      type: String,
      required: true,
    },
    paramName: {
      type: String,
      required: false,
      default: 'signing_token',
    },
  },
  data() {
    return {
      signingToken: this.existingSigningToken,
      isFresh: false,
      isConfirmed: false,
    };
  },
  computed: {
    alertState() {
      if (this.initializeSigningToken) {
        return NEW_TOKEN_STATE;
      }
      if (!this.existingSigningToken && !this.isFresh) {
        return NO_TOKEN_STATE;
      }
      if (this.isFresh) {
        return REGENERATED_TOKEN_STATE;
      }

      return EXISTING_TOKEN_STATE;
    },
    alertVariant() {
      switch (this.alertState) {
        case NO_TOKEN_STATE:
          return 'info';
        case REGENERATED_TOKEN_STATE:
          return 'warning';
        case EXISTING_TOKEN_STATE:
          return 'tip';
        case NEW_TOKEN_STATE:
          return 'info';
        default:
          return 'info';
      }
    },
    alertDescription() {
      switch (this.alertState) {
        case NO_TOKEN_STATE:
          return sprintf(
            __(
              'Signing tokens are used to generate a %{codeStart}X-Gitlab-Signature%{codeEnd} header for request authentication. Generate a token to secure your webhooks.',
            ),
          );
        case REGENERATED_TOKEN_STATE:
          return sprintf(
            __(
              'A new siging token has been generated. Saving the form will invalidate any previous signing token. After the form is saved, you will no longer be able to view the signing token. Record this value and keep it secure.',
            ),
          );
        case EXISTING_TOKEN_STATE:
          return sprintf(
            __(
              'Signing tokens are used to generate an %{codeStart}X-Gitlab-Signature%{codeEnd} header for request authentication. The signing token for this webhook is set and may no longer be viewed until it is regenergated again.',
            ),
          );
        case NEW_TOKEN_STATE:
          return sprintf(
            __(
              'A new signing token has been generated. Signing tokens are used to generate a %{codeStart}X-Gitlab-Signature%{codeEnd} header for request authentication. Record this value and keep it secure.',
            ),
          );
        default:
          return '';
      }
    },
    tokenActionText() {
      if (this.alertState === NEW_TOKEN_STATE) {
        return null;
      }
      if (this.alertState === NO_TOKEN_STATE) {
        return __('Generate token');
      }
      return __('Regenerate token');
    },
  },
  mounted() {
    if (this.initializeSigningToken === true) {
      this.signingToken = this.generateRandomToken();
      this.isFresh = true;
    }
  },
  methods: {
    onRegenerate() {
      this.signingToken = this.generateRandomToken();
      this.isFresh = true;
      this.signingTokenSet = true;
    },
    generateRandomToken() {
      return randomHash(32);
    },
  },
};
</script>

<template>
  <gl-alert
    :variant="alertVariant"
    :dismissible="false"
    :primary-button-text="tokenActionText"
    :secondary-button-text="__('Learn more')"
    secondary-button-link="https://docs.gitlab.com/ee/user/project/integrations/webhooks.html#secure-your-webhooks"
    class="form-sizer gl-mb-5"
    @primaryAction="onRegenerate"
  >
    <signing-token-field :signing-token="signingToken" :is-fresh="isFresh" :name="paramName" />
    <gl-sprintf :message="alertDescription">
      <template #code="{ content }">
        <code>{{ content }}</code>
      </template>
    </gl-sprintf>
  </gl-alert>
</template>

<style>
.form-sizer {
  max-width: 35rem;
}
</style>
