import { withVuexStore } from 'storybook_addons/vuex_store';
import LicenseManagement from 'ee/vue_shared/license_compliance/license_management.vue';
// import { LICENSE_MANAGEMENT } from 'ee/vue_shared/license_compliance/store/constants';
import {
  allowedLicense,
  deniedLicense,
} from '../../../../../spec/frontend/vue_shared/license_compliance/mock_data';

const Template = (args, { argTypes, createVuexStore }) => ({
  components: { LicenseManagement },
  props: Object.keys(argTypes),
  template: '<LicenseManagement v-bind="$props" />',
  store: createVuexStore({
    modules: {
      licenseManagement: {
        // Namespaced module
        namespaced: true,
        state: {
          managedLicenses: [allowedLicense, deniedLicense],
          isLoadingManagedLicenses: false,
          isAdmin: true,
          knownLicenses: [],
        },
        getters: {
          isAddingNewLicense: () => false,
          hasPendingLicenses: () => false,
          isLicenseBeingUpdated: () => () => false,
        },
        actions: {
          fetchManagedLicenses: () => ['one', 'two'], // Placeholder action
          setLicenseApproval: () => {}, // Placeholder action
        },
      },
    },
  }),
});

export default {
  component: LicenseManagement,
  title: 'ee/vue_shared/license_compliance/LicenseManagement',
  decorators: [withVuexStore],
};

// Story variations
export const WithLicensesAsAdmin = Template.bind({});
// WithLicensesAsAdmin.args = {
//   isAdmin: true,
// };
// WithLicensesAsAdmin.storyName = 'With Licenses as Admin'; // More descriptive name
// WithLicensesAsAdmin.mocks = {
//   // Use mocks to populate store state
//   $store: {
//     state: {
//       [LICENSE_MANAGEMENT]: {
//         managedLicenses: [allowedLicense, deniedLicense],
//         isLoadingManagedLicenses: false,
//         isAdmin: true,
//         knownLicenses: [],
//       },
//     },
//   },
// };

// Add more stories for different scenarios (e.g., as developer, loading states)
