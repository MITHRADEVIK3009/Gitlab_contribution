<script>
import SessionExpireModal from '~/authentication/sessions/components/session_expire_modal.vue';
import { getExpiringSamlSession } from '../saml_sessions';

export default {
  components: {
    SessionExpireModal,
  },
  props: {
    samlProviderId: {
      type: Number,
      required: true,
    },
    samlSessionsUrl: {
      type: String,
      required: true,
    },
  },
  data() {
    return {
      sessionTimeout: null,
    };
  },
  async created() {
    const session = await getExpiringSamlSession({
      samlProviderId: this.samlProviderId,
      url: this.samlSessionsUrl,
    });

    this.sessionTimeout = session?.timeRemainingMs;
  },
};
</script>

<template>
  <session-expire-modal
    v-if="sessionTimeout"
    :message="
      s__(
        'SAML|Your SAML session has expired. Please, reload the page and sign in again, if necessary.',
      )
    "
    :session-timeout="sessionTimeout"
    :title="s__('SAML|Your SAML session has expired')"
  />
</template>
