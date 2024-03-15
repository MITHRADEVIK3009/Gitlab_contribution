<script>
import axios from '~/lib/utils/axios_utils';
import { createAlert, VARIANT_DANGER } from '~/alert';
import SubscribeForm from './beta_participation/subscribe.vue'
import ControlForm from './beta_participation/control.vue'

export default {
  name: 'BetaProgramControls',
  components: {
    SubscribeForm, ControlForm,
  },
  inject: {
    betaProgram: {
      type: Object,
      required: true,
    },
    groupSettingsBetaProgramPath: {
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
        await axios.post(this.groupSettingsBetaProgramPath);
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
        await axios.delete(this.groupSettingsBetaProgramPath);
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
  <div class="gl-my-6">
    <control-form v-if="subscribed" @cancel="unsubscribe" />
    <subscribe-form v-else @submit="subscribe" />
  </div>
</template>
