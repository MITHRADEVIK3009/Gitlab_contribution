import IssueWeight from './issue_weight.vue';

export default {
  component: IssueWeight,
  title: 'ee/issues/IssueWeight',
};

const Template = (args, { argTypes }) => ({
  components: { IssueWeight },
  provide: {},
  props: Object.keys(argTypes),
  template: '<issue-weight v-bind="$props" />',
});

export const Default = Template.bind({});
Default.args = {};
