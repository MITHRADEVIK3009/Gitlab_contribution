<!-- eslint-disable vue/multi-word-component-names -->
<script>
import { GlSprintf } from '@gitlab/ui';
import { s__ } from '~/locale';

import DetailsRow from '~/vue_shared/components/registry/details_row.vue';
import DetailsTable from '~/vue_shared/components/registry/details_table.vue';

export default {
  i18n: {
    recipeText: s__('PackageRegistry|Recipe: %{recipe}'),
    packageInformationText: s__('PackageRegistry|Package'),
    userChannelText: s__('PackageRegistry|User/channel'),
    osText: s__('PackageRegistry|OS'),
    architectureText: s__('PackageRegistry|Architecture'),
    buildTypeText: s__('PackageRegistry|Build type'),
    compilerInformationText: s__('PackageRegistry|Compiler'),
    compilerText: s__('PackageRegistry|Name'),
    compilerVersionText: s__('PackageRegistry|Version'),
    compilerLibcxxText: s__('PackageRegistry|C++ standard library'),
    compilerCppstdText: s__('PackageRegistry|C++ standard version'),
  },
  components: {
    DetailsRow,
    DetailsTable,
    GlSprintf,
  },
  props: {
    packageMetadata: {
      type: Object,
      required: true,
    },
  },
  data() {
    return {
      packageInfo: [
        {
          label: this.$options.i18n.userChannelText,
          value: `${this.packageMetadata.packageUsername}/${this.packageMetadata.packageChannel}`,
        },
        { label: this.$options.i18n.osText, value: this.packageMetadata.os },
        { label: this.$options.i18n.architectureText, value: this.packageMetadata.architecture },
        { label: this.$options.i18n.buildTypeText, value: this.packageMetadata.buildType },
      ],
      compilerInfo: [
        { label: this.$options.i18n.compilerText, value: this.packageMetadata.compiler },
        {
          label: this.$options.i18n.compilerVersionText,
          value: this.packageMetadata.compilerVersion,
        },
        {
          label: this.$options.i18n.compilerLibcxxText,
          value: this.packageMetadata.compilerLibcxx,
        },
        {
          label: this.$options.i18n.compilerCppstdText,
          value: this.packageMetadata.compilerCppstd,
        },
      ],
    };
  },
};
</script>

<template>
  <div class="gl-mt-3">
    <details-row dashed icon="information-o" padding="gl-p-4" data-testid="conan-recipe">
      <gl-sprintf :message="$options.i18n.recipeText">
        <template #recipe>{{ packageMetadata.recipe }}</template>
      </gl-sprintf>
    </details-row>
    <details-table
      dashed
      icon="package"
      padding="gl-p-4"
      :title="$options.i18n.packageInformationText"
      :info="packageInfo"
      data-testid="package-info"
    />
    <details-table
      icon="code"
      padding="gl-p-4"
      :title="$options.i18n.compilerInformationText"
      :info="compilerInfo"
      data-testid="compiler-info"
    />
  </div>
</template>
