<script>
import { GlButton } from '@gitlab/ui';
import UserFeaturesList from './user_features_list.vue';
import GroupFeaturesList from './group_features_list.vue';

export default {
  name: 'BetaProgramControlForm',
  components: {
    GlButton,
    UserFeaturesList,
    GroupFeaturesList,
  },
  inject: {
    betaProgram: {
      type: Object,
      required: true,
    },
  },
  data() {
    return {
      loading: false,
    };
  },
  methods: {
    async unsubscribeWrapper() {
      this.loading = true
      await this.$emit('cancel')
      this.loading = false
    },
  },
}
</script>

<template>
  <div>
    <div class="gl-my-8">
      <h5>Currently available features that belong to group/project level:</h5>
      <group-features-list />
    </div>

    <div class="gl-my-8">
      <h5>Features belong to user level only:</h5>
      <user-features-list />
    </div>

    <gl-form-group>
      <gl-button
        :disabled="loading"
        variant="danger"
        @click="unsubscribeWrapper"
      >
        Leave Beta program participation
      </gl-button>
    </gl-form-group>
  </div>
</template>
