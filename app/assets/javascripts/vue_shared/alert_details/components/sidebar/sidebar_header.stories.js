import SidebarHeader from '~/vue_shared/alert_details/components/sidebar/sidebar_header.vue';

export default {
  component: SidebarHeader,
  title: 'vue_shared/alert_details/sidebar/sidebar_header',
};

const Template = (args, { argTypes }) => ({
  components: { SidebarHeader },
  props: Object.keys(argTypes),
  template: '<sidebar-header v-bind="$props" />',
});

export const Default = Template.bind({});
Default.args = {
  alert: {},
  projectPath: '',
  sidebarCollapsed: false,
};
