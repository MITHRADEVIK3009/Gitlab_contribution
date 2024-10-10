import SidebarAssignee from '~/vue_shared/alert_details/components/sidebar/sidebar_assignee.vue';

export default {
  component: SidebarAssignee,
  title: 'vue_shared/alert_details/sidebar/sidebar_assignee',
};

const Template = (args, { argTypes }) => ({
  components: { SidebarAssignee },
  props: Object.keys(argTypes),
  template: '<sidebar-assignee v-bind="$props" />',
});

export const Default = Template.bind({});
Default.args = {
  user: {
    username: 'john.doe',
    name: 'John Doe',
    avatar_url: 'https://www.gravatar.com/avatar/00000000000000000000000000000000?d=identicon',
  },
  active: false,
};
