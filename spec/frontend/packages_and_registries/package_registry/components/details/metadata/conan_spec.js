import { GlSprintf } from '@gitlab/ui';
import { shallowMountExtended } from 'helpers/vue_test_utils_helper';
import { conanMetadata } from 'jest/packages_and_registries/package_registry/mock_data';
import component from '~/packages_and_registries/package_registry/components/details/metadata/conan.vue';
import DetailsRow from '~/vue_shared/components/registry/details_row.vue';
import DetailsTable from '~/vue_shared/components/registry/details_table.vue';

describe('Conan Metadata', () => {
  let wrapper;

  const mountComponent = () => {
    wrapper = shallowMountExtended(component, {
      propsData: {
        packageMetadata: conanMetadata(),
      },
      stubs: {
        DetailsRow,
        GlSprintf,
        DetailsTable,
      },
    });
  };

  const findConanRecipe = () => wrapper.findByTestId('conan-recipe');
  const findPackageInfo = () => wrapper.findByTestId('package-info');
  const findCompilerInfo = () => wrapper.findByTestId('compiler-info');

  beforeEach(() => {
    mountComponent();
  });

  it.each`
    name        | finderFunction     | text                                                       | icon
    ${'recipe'} | ${findConanRecipe} | ${'Recipe: package-8/1.0.0@gitlab-org+gitlab-test/stable'} | ${'information-o'}
  `('$name element', ({ finderFunction, text, icon }) => {
    const element = finderFunction();
    expect(element.exists()).toBe(true);
    expect(element.text()).toBe(text);
    expect(element.props('icon')).toBe(icon);
  });

  describe('Package information', () => {
    it('passes the correct props to DetailsTable', () => {
      const packageInfo = findPackageInfo();
      expect(packageInfo.exists()).toBe(true);

      const expectedPackageInfo = [
        { label: 'User/Channel', value: 'gitlab-org+gitlab-test/stable' },
        { label: 'OS', value: 'Windows 10' },
        { label: 'Architecture', value: 'x86_64' },
        { label: 'Build type', value: 'Release' },
      ];

      expect(packageInfo.props()).toMatchObject({
        title: 'Package information:',
        info: expectedPackageInfo,
        icon: 'package',
      });
    });
  });

  describe('Compiler information', () => {
    it('passes the correct props to DetailsTable', () => {
      const compilerInfo = findCompilerInfo();
      expect(compilerInfo.exists()).toBe(true);

      const expectedCompilerInfo = [
        { label: 'Compiler', value: 'gcc' },
        { label: 'Compiler version', value: '9.3' },
        { label: 'Compiler libcxx', value: 'libstdc++11' },
        { label: 'Compiler cppstd', value: 'C++17' },
      ];

      expect(compilerInfo.props()).toMatchObject({
        title: 'Compiler information:',
        info: expectedCompilerInfo,
        icon: 'code',
      });
    });
  });
});
