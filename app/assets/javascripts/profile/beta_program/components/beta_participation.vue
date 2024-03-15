<script>
import axios from '~/lib/utils/axios_utils';
import { createAlert, VARIANT_DANGER } from '~/alert';
import SubscribeForm from './beta_participation/subscribe.vue'
import ControlForm from './beta_participation/control.vue'

export default {
  name: 'BetaParticipation',
  components: {
    SubscribeForm,
    ControlForm,
  },
  inject: {
    betaProgram: {
      type: Object,
      required: true,
    },
    profileBetaProgramPath: {
      type: String,
      required: true,
    }
  },
  data() {
    return {
      subscribed: false,
    }
  },
  mounted() {
    this.subscribed = this.betaProgram.enabled
  },
  methods: {
    async subscribe() {
      try {
        await axios.post(this.profileBetaProgramPath);
        this.subscribed = true
      } catch (e) {
        createAlert({
          message: e.message,
          variant: VARIANT_DANGER,
        });
      }
    },
    async unsubscribe() {
      try {
        await axios.delete(this.profileBetaProgramPath);
        this.subscribed = false
      } catch (e) {
        createAlert({
          message: e.message,
          variant: VARIANT_DANGER,
        });
      }
    },
  },
}
</script>

<template>
  <div class="js-search-settings-section">
    <h4>Beta & Experimental features</h4>
    <subscribe-form v-if="!subscribed" @submit="subscribe" />
    <control-form v-else @cancel="unsubscribe" />
  </div>
</template>
