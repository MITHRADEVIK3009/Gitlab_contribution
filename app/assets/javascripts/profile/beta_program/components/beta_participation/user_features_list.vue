<script>
import { GlButton, GlTableLite, GlLink, GlBadge } from '@gitlab/ui';
import axios from '~/lib/utils/axios_utils';
import { createAlert, VARIANT_DANGER } from '~/alert';

export default {
  name: 'BetaProgramFeaturesList',
  components: {
    GlButton,
    GlTableLite,
    GlLink,
    GlBadge,
  },
  inject: {
    betaProgram: {
      type: Object,
      required: true,
    },
  },
  fields: [
    {
      key: 'feature_name',
      label: 'Feature name',
    },
    {
      key: 'description',
      label: 'Description',
    },
    {
      key: 'links',
      label: 'Links',
    },
    {
      key: 'actions',
      label: 'Control',
    },
  ],
  data() {
    return {
      items: [],
      loadingItems: [],
    };
  },
  mounted() {
    this.items = [...this.betaProgram.features];
  },
  methods: {
    async toggleFeature(item) {
      this.loadingItems.push(item.feature_id)
      try {
        if (item.enabled) {
          await axios.post(item.disable_path)
        } else {
          await axios.post(item.enable_path)
        }
        item.enabled = !item.enabled
      } catch (e) {
        createAlert({
          message: e.message,
          variant: VARIANT_DANGER,
        });
      }
      const index = this.loadingItems.indexOf(item.feature_id)
      this.loadingItems.splice(index, 1)
    },
  },
}
</script>

<template>
  <gl-table-lite
    :fields="$options.fields"
    :items="items"
  >
    <template #cell(feature_name)="data">
      {{ data.item.information.feature_name }}
      <gl-badge variant="info" v-if="data.item.information.stage == 'beta'">Beta</gl-badge>
      <gl-badge variant="neutral" v-if="data.item.information.stage == 'experimental'">Beta</gl-badge>
    </template>
    <template #cell(description)="data">
      {{ data.item.information.description }}
    </template>
    <template #cell(links)="data">
      <div class="gl-display-inline">
        <gl-link :href="data.item.information.documentation_link" class="gl-mx-1">Documentation</gl-link>
        <gl-link :href="data.item.information.leave_feedback_link" class="gl-mx-1">Leave feedback</gl-link>
      </div>
    </template>
    <template #cell(actions)="data">
      <gl-button :disabled="loadingItems.includes(data.item.feature_id)" @click="toggleFeature(data.item)">
        {{ data.item.enabled ? 'Disable' : 'Enable' }}
      </gl-button>
    </template>
  </gl-table-lite>
</template>
