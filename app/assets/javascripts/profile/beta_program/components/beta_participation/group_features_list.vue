<script>
import { GlTableLite, GlLink, GlBadge } from '@gitlab/ui';

export default {
  name: 'BetaProgramControlForm',
  components: {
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
      key: 'enabled_in_groups',
      label: 'Using in',
    },
  ],
  data() {
    return {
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
        // {
        //   feature_name: 'Security policy scope',
        //   description: 'Create and enforce custom CI jobs and scripts using this new policy action.',
        //   docs_link: '#',
        //   feedback_issue_link: 'https://gitlab.com/gitlab-org/gitlab/-/issues/420920',
        //   enabled: false,
        //   subgroupsEnable: false,
        //   badge: 'experimental',
        // },
      ]
    };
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

      <template #cell(enabled_in_groups)="data">
        <gl-link href="http://localhost:3000/twitter" class="gl-mx-1">Twitter</gl-link>
      </template>
    </gl-table-lite>
  </div>
</template>
