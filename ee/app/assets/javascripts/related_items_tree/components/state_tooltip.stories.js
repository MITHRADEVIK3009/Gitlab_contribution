import StateTooltip from './state_tooltip.vue';

export default {
  component: StateTooltip,
  title: 'ee/related_items_tree/StateTooltip',
};

const Template = (args, { argTypes }) => ({
  components: { StateTooltip },
  provide: {},
  props: Object.keys(argTypes),
  template: '<state-tooltip v-bind="$props" />',
});

const currentDate = new Date();
const mockCreatedAt = `${currentDate.getFullYear() - 2}-${
  currentDate.getMonth() + 1
}-${currentDate.getDate()}`;
const mockClosedAt = `${currentDate.getFullYear() - 1}-${
  currentDate.getMonth() + 1
}-${currentDate.getDate()}`;

export const Default = Template.bind({});
Default.args = {
  getTargetRef: () => {},
  isOpen: false,
  path: '/foo/bar#1',
  state: 'closed',
  createdAt: mockCreatedAt,
  closedAt: mockClosedAt,
};
