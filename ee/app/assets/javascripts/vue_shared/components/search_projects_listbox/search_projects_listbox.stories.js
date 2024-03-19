import Vue from 'vue';
import VueApollo from 'vue-apollo';
import SelectProjectListbox from './search_projects_listbox.vue';

Vue.use(VueApollo);

const Template = (_, { argTypes, createVueApollo }) => {
  return {
    components: { SelectProjectListbox },
    apolloProvider: createVueApollo(),
    provide: {
      emptyStateSvgPath: '',
    },
    props: Object.keys(argTypes),
    template: '<collapsible-listbox v-bind="$props" v-on="$props/>',
  };
};

export default {
  component: SelectProjectListbox,
  title: 'vue_shared/search_projects_listbox/search_projects_listbox.vue',
};

export const Default = Template.bind({});

Default.args = {};
