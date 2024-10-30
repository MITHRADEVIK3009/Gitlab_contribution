import ProjectPipeline from './project_pipeline.vue';

export default {
  component: ProjectPipeline,
  title: 'vue_shared/dashboards/ProjectPipeline',
};

const Template = (args, { argTypes }) => ({
  components: { ProjectPipeline },
  provide: {},
  props: Object.keys(argTypes),
  template: '<project-pipeline v-bind="$props" />',
});

export const Default = Template.bind({});
Default.args = {};
