import SidebarStatus from '~/vue_shared/alert_details/components/sidebar/sidebar_status.vue';

export default {
  component: SidebarStatus,
  title: 'vue_shared/alert_details/sidebar/sidebar_status',
};

const Template = (args, { argTypes }) => ({
  components: { SidebarStatus },
  props: Object.keys(argTypes),
  template: '<sidebar-status v-bind="$props" />',
});

export const Default = Template.bind({});
Default.args = {
  projectPath: 'gitlab-org/gitlab',
  alert: {
    status: 'success',
  },
};
