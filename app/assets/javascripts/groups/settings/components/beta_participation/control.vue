<script>
import { GlButton, GlFormGroup, GlFormCheckbox, GlTableLite, GlLink, GlBadge } from '@gitlab/ui';

export default {
  name: 'BetaProgramControlForm',
  components: {
    GlButton,
    GlFormGroup,
    GlFormCheckbox,
    GlTableLite,
    GlLink,
    GlBadge,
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
      key: 'apply_subgroups',
      label: 'Apply to subgroups',
    },
    {
      key: 'actions',
      label: 'Control',
    },
  ],
  data() {
    return {
      loading: false,
      items: [
        {
          feature_name: 'Security policy pipeline execution action',
          description: 'Create and enforce custom CI jobs and scripts using this new policy action.',
          docs_link: '#',
          feedback_issue_link: 'https://gitlab.com/gitlab-org/gitlab/-/issues/420920',
          enabled: false,
          subgroupsEnable: false,
          badge: 'experimental',
        },
        {
          feature_name: 'Security policy scope',
          description: 'Create and enforce custom CI jobs and scripts using this new policy action.',
          docs_link: '#',
          feedback_issue_link: 'https://gitlab.com/gitlab-org/gitlab/-/issues/420920',
          enabled: false,
          subgroupsEnable: false,
          badge: 'experimental',
        },
      ]
    };
  },
  methods: {
    toggleFeature(item) {
      item.enabled = !item.enabled
    },
    async unsubscribeWrapper() {
      this.loading = true
      await this.$emit('cancel')
      this.loading = false
    },
  },
}
</script>

<template>
  <div class="gl-my-6">
    <gl-table-lite
      :fields="$options.fields"
      :items="items"
    >
      <template #cell(feature_name)="data">
        {{ data.item.feature_name }}
        <gl-badge variant="info" v-if="data.item.badge === 'beta'">Beta</gl-badge>
        <gl-badge variant="neutral" v-if="data.item.badge === 'experimental'">Experiment</gl-badge>
      </template>
      <template #cell(links)="data">
        <div class="gl-display-inline">
          <gl-link href="#" class="gl-mx-1">Documentation</gl-link>
          <gl-link href="#" class="gl-mx-1">Leave feedback</gl-link>
        </div>
      </template>

      <template #cell(apply_subgroups)="data">
        <gl-form-checkbox v-model="data.item.subgroupsEnable" :id="`${data.item.feature_name}-subgroups-toggle`">&nbsp;</gl-form-checkbox>
      </template>

      <template #cell(actions)="data">
        <gl-button @click="toggleFeature(data.item)">{{ data.item.enabled ? 'Disable' : 'Enable' }}</gl-button>
      </template>
    </gl-table-lite>
    <gl-form-group>
      <gl-button
        :disabled="loading"
        variant="danger"
        @click="unsubscribeWrapper"
      >
        Exclude group from Beta program
      </gl-button>
    </gl-form-group>
  </div>
</template>
