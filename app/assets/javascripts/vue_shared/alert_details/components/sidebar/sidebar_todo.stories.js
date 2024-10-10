import SidebarTodo from '~/vue_shared/alert_details/components/sidebar/sidebar_todo.vue';

export default {
  component: SidebarTodo,
  title: 'vue_shared/alert_details/sidebar/sidebar_todo',
};

const Template = (args, { argTypes }) => ({
  components: { SidebarTodo },
  props: Object.keys(argTypes),
  template: '<sidebar-todo v-bind="$props" />',
});

export const Default = Template.bind({});
Default.args = {
  alert: {
    iid: '1',
    todos: {
      nodes: [],
    },
  },
  projectPath: 'gitlab-org/gitlab',
  sidebarCollapsed: false,
};
