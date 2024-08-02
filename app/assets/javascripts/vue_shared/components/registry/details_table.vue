<script>
import { GlSprintf } from '@gitlab/ui';
import DetailsRow from '~/vue_shared/components/registry/details_row.vue';

export default {
  name: 'DetailsTable',
  components: {
    DetailsRow,
    GlSprintf,
  },
  props: {
    dashed: {
      type: Boolean,
      required: false,
    },
    icon: {
      type: String,
      required: true,
    },
    padding: {
      type: String,
      required: false,
      default: undefined, // Use the details-row component default
    },
    title: {
      type: String,
      required: true,
    },
    info: {
      type: Array,
      required: true,
    },
  },
};
</script>
<template>
  <details-row :dashed="dashed" :icon="icon" :padding="padding">
    <template #default>
      <gl-sprintf :message="title" />
      <table class="table !gl-mb-0 gl-mt-4">
        <tbody>
          <tr v-for="item in info" :key="item.label">
            <td class="!gl-border-0 !gl-leading-1">{{ item.label }}</td>
            <td class="!gl-border-0 !gl-leading-1">
              <strong>{{ item.value }}</strong>
            </td>
          </tr>
        </tbody>
      </table>
    </template>
  </details-row>
</template>
