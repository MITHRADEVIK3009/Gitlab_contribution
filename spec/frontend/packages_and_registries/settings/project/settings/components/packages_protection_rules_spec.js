import { GlLoadingIcon, GlKeysetPagination, GlModal } from '@gitlab/ui';
import Vue from 'vue';
import VueApollo from 'vue-apollo';
import { mountExtended, extendedWrapper } from 'helpers/vue_test_utils_helper';
import createMockApollo from 'helpers/mock_apollo_helper';
import waitForPromises from 'helpers/wait_for_promises';
import { getBinding } from 'helpers/vue_mock_directive';
import PackagesProtectionRules from '~/packages_and_registries/settings/project/components/packages_protection_rules.vue';
import PackagesProtectionRuleForm from '~/packages_and_registries/settings/project/components/packages_protection_rule_form.vue';
import SettingsBlock from '~/packages_and_registries/shared/components/settings_block.vue';
import graphMutationDeleteProtectionRule from '~/packages_and_registries/settings/project/graphql/mutations/delete_packages_protection_rule.mutation.graphql';
import graphMutationUpdateProtectionRule from '~/packages_and_registries/settings/project/graphql/mutations/update_packages_protection_rule.mutation.graphql';
import graphQueryProtectionRules from '~/packages_and_registries/settings/project/graphql/queries/get_packages_protection_rules.query.graphql';
import {
  packagesProtectionRuleQueryPayload,
  packagesProtectionRulesData,
  deletePackagesProtectionRuleMutationPayload,
  updatePackagesProtectionRuleMutationPayload,
} from '../mock_data';

Vue.use(VueApollo);

describe('Packages protection rules project settings', () => {
  let wrapper;
  let fakeApollo;

  const defaultProvidedValues = {
    projectPath: 'path',
  };

  const $toast = { show: jest.fn() };

  const findSettingsBlock = () => wrapper.findComponent(SettingsBlock);
  const findTable = () =>
    extendedWrapper(wrapper.findByRole('table', { name: /protected packages/i }));
  const findTableBody = () => extendedWrapper(findTable().findAllByRole('rowgroup').at(1));
  const findTableRow = (i) => extendedWrapper(findTableBody().findAllByRole('row').at(i));
  const findTableRowButtonDelete = (i) => findTableRow(i).findByRole('button', { name: /delete/i });
  const findTableLoadingIcon = () => wrapper.findComponent(GlLoadingIcon);
  const findAddProtectionRuleForm = () => wrapper.findComponent(PackagesProtectionRuleForm);
  const findAddProtectionRuleFormSubmitButton = () =>
    wrapper.findByRole('button', { name: /add protection rule/i });
  const findAlert = () => wrapper.findByRole('alert');
  const findDeleteProtectionRuleConfirmationModal = () => wrapper.findComponent(GlModal);

  const mountComponent = (mountFn = mountExtended, provide = defaultProvidedValues, config) => {
    wrapper = mountFn(PackagesProtectionRules, {
      stubs: {
        SettingsBlock,
        GlModal: true,
      },
      mocks: {
        $toast,
      },
      provide,
      ...config,
    });
  };

  const createComponent = ({
    mountFn = mountExtended,
    provide = defaultProvidedValues,
    protectionRulesQueryResolver = jest
      .fn()
      .mockResolvedValue(packagesProtectionRuleQueryPayload()),
    deleteProtectionRuleMutationResolver = jest
      .fn()
      .mockResolvedValue(deletePackagesProtectionRuleMutationPayload()),
    updateProtectionRuleMutationResolver = jest
      .fn()
      .mockResolvedValue(updatePackagesProtectionRuleMutationPayload()),
    config = {},
  } = {}) => {
    const requestHandlers = [
      [graphQueryProtectionRules, protectionRulesQueryResolver],
      [graphMutationDeleteProtectionRule, deleteProtectionRuleMutationResolver],
      [graphMutationUpdateProtectionRule, updateProtectionRuleMutationResolver],
    ];

    fakeApollo = createMockApollo(requestHandlers);

    mountComponent(mountFn, provide, {
      apolloProvider: fakeApollo,
      ...config,
    });
  };

  it('renders the setting block with table', async () => {
    createComponent();

    await waitForPromises();

    expect(findSettingsBlock().exists()).toBe(true);
    expect(findTable().exists()).toBe(true);
  });

  describe('table "package protection rules"', () => {
    it('renders table with packages protection rules', async () => {
      createComponent();

      await waitForPromises();

      expect(findTable().exists()).toBe(true);

      packagesProtectionRuleQueryPayload().data.project.packagesProtectionRules.nodes.forEach(
        (protectionRule, i) => {
          expect(findTableRow(i).text()).toContain(protectionRule.packageNamePattern);
          expect(findTableRow(i).text()).toContain('npm');
          expect(findTableRow(i).text()).toContain('Maintainer');
        },
      );
    });

    it('displays table in busy state and shows loading icon inside table', async () => {
      createComponent();

      expect(findTableLoadingIcon().exists()).toBe(true);
      expect(findTableLoadingIcon().attributes('aria-label')).toBe('Loading');

      expect(findTable().attributes('aria-busy')).toBe('true');

      await waitForPromises();

      expect(findTableLoadingIcon().exists()).toBe(false);
      expect(findTable().attributes('aria-busy')).toBe('false');
    });

    it('calls graphql api query', () => {
      const protectionRulesQueryResolver = jest
        .fn()
        .mockResolvedValue(packagesProtectionRuleQueryPayload());
      createComponent({ protectionRulesQueryResolver });

      expect(protectionRulesQueryResolver).toHaveBeenCalledWith(
        expect.objectContaining({ projectPath: defaultProvidedValues.projectPath }),
      );
    });

    describe('table pagination', () => {
      const findPagination = () => wrapper.findComponent(GlKeysetPagination);

      it('renders pagination', async () => {
        createComponent();

        await waitForPromises();

        expect(findPagination().exists()).toBe(true);
        expect(findPagination().props()).toMatchObject({
          endCursor: '10',
          startCursor: '0',
          hasNextPage: true,
          hasPreviousPage: false,
        });
      });

      it('calls initial graphql api query with pagination information', () => {
        const protectionRulesQueryResolver = jest
          .fn()
          .mockResolvedValue(packagesProtectionRuleQueryPayload());
        createComponent({ protectionRulesQueryResolver });

        expect(protectionRulesQueryResolver).toHaveBeenCalledWith(
          expect.objectContaining({
            projectPath: defaultProvidedValues.projectPath,
            first: 10,
          }),
        );
      });

      it('show alert when GraphQL request fails', async () => {
        const protectionRuleQueryResolverRejectedErrorMessage = 'Error protectionRuleQueryResolver';
        const protectionRulesQueryResolver = jest
          .fn()
          .mockRejectedValue(new Error(protectionRuleQueryResolverRejectedErrorMessage));

        createComponent({ protectionRulesQueryResolver });

        await waitForPromises();

        expect(findAlert().isVisible()).toBe(true);
        expect(findAlert().text()).toBe(protectionRuleQueryResolverRejectedErrorMessage);
      });

      describe('when button "Previous" is clicked', () => {
        const protectionRulesQueryResolver = jest
          .fn()
          .mockResolvedValueOnce(
            packagesProtectionRuleQueryPayload({
              nodes: packagesProtectionRulesData.slice(10),
              pageInfo: {
                hasNextPage: false,
                hasPreviousPage: true,
                startCursor: '10',
                endCursor: '16',
              },
            }),
          )
          .mockResolvedValueOnce(packagesProtectionRuleQueryPayload());

        const findPaginationButtonPrev = () =>
          extendedWrapper(findPagination()).findByRole('button', { name: /previous/i });

        beforeEach(async () => {
          createComponent({ protectionRulesQueryResolver });

          await waitForPromises();

          findPaginationButtonPrev().trigger('click');
        });

        it('sends a second graphql api query with new pagination params', () => {
          expect(protectionRulesQueryResolver).toHaveBeenCalledTimes(2);
          expect(protectionRulesQueryResolver).toHaveBeenLastCalledWith(
            expect.objectContaining({
              before: '10',
              last: 10,
              projectPath: 'path',
            }),
          );
        });
      });

      describe('when button "Next" is clicked', () => {
        const protectionRulesQueryResolver = jest
          .fn()
          .mockResolvedValueOnce(packagesProtectionRuleQueryPayload())
          .mockResolvedValueOnce(
            packagesProtectionRuleQueryPayload({
              nodes: packagesProtectionRulesData.slice(10),
              pageInfo: {
                hasNextPage: true,
                hasPreviousPage: false,
                startCursor: '1',
                endCursor: '10',
              },
            }),
          );

        const findPaginationButtonNext = () =>
          extendedWrapper(findPagination()).findByRole('button', { name: /next/i });

        beforeEach(async () => {
          createComponent({ protectionRulesQueryResolver });

          await waitForPromises();

          findPaginationButtonNext().trigger('click');
        });

        it('sends a second graphql api query with new pagination params', () => {
          expect(protectionRulesQueryResolver).toHaveBeenCalledTimes(2);
          expect(protectionRulesQueryResolver).toHaveBeenLastCalledWith(
            expect.objectContaining({
              after: '10',
              first: 10,
              projectPath: 'path',
            }),
          );
        });
      });
    });

    describe('column "Push protected up to access level" with selectbox (combobox)', () => {
      const findComboboxInTableRow = (i) =>
        extendedWrapper(
          findTableRow(i).findByRole('combobox', { name: /push protected up to access level/i }),
        );

      it('contains combobox with respective access level', async () => {
        createComponent();

        await waitForPromises();

        expect(findComboboxInTableRow(0).isVisible()).toBe(true);
        expect(findComboboxInTableRow(0).attributes('disabled')).toBeUndefined();
        expect(findComboboxInTableRow(0).element.value).toBe(
          packagesProtectionRulesData[0].pushProtectedUpToAccessLevel,
        );
      });

      it('contains combobox with allowed access levels', async () => {
        createComponent();

        await waitForPromises();

        ['Developer', 'Maintainer', 'Owner'].forEach((optionName) => {
          const selectOption = findComboboxInTableRow(0).findByRole('option', { name: optionName });
          expect(selectOption.exists()).toBe(true);
        });
      });

      describe('when value changes', () => {
        const accessLevelValueOwner = 'OWNER';
        const accessLevelValueMaintainer = 'MAINTAINER';
        const accessLevelValueDeveloper = 'DEVELOPER';

        it('only changes the value of the selectbox in the same row', async () => {
          createComponent();

          await waitForPromises();

          expect(findComboboxInTableRow(0).props('value')).toBe(accessLevelValueMaintainer);
          await findComboboxInTableRow(0).setValue(accessLevelValueOwner);
          expect(findComboboxInTableRow(0).props('value')).toBe(accessLevelValueOwner);

          expect(findComboboxInTableRow(1).props('value')).toBe(accessLevelValueMaintainer);
          await findComboboxInTableRow(1).setValue(accessLevelValueDeveloper);
          expect(findComboboxInTableRow(1).props('value')).toBe(accessLevelValueDeveloper);

          expect(findComboboxInTableRow(0).props('value')).toBe(accessLevelValueOwner);
        });

        it('sends graphql mutation', async () => {
          const updateProtectionRuleMutationResolver = jest
            .fn()
            .mockResolvedValue(updatePackagesProtectionRuleMutationPayload());

          createComponent({ updateProtectionRuleMutationResolver });

          await waitForPromises();

          await findComboboxInTableRow(0).setValue(accessLevelValueOwner);

          expect(updateProtectionRuleMutationResolver).toHaveBeenCalledTimes(1);
          expect(updateProtectionRuleMutationResolver).toHaveBeenCalledWith({
            input: {
              id: packagesProtectionRulesData[0].id,
              pushProtectedUpToAccessLevel: accessLevelValueOwner,
            },
          });
        });

        it('disables only the changed selectbox and keeps other selectboxes in other table rows active when graphql mutation is in progress', async () => {
          createComponent();

          await waitForPromises();

          await findComboboxInTableRow(0).setValue(accessLevelValueOwner);

          expect(findComboboxInTableRow(0).props('disabled')).toBe(true);
          expect(findComboboxInTableRow(1).props('disabled')).toBe(false);

          await waitForPromises();

          expect(findComboboxInTableRow(0).props('disabled')).toBe(false);
          expect(findComboboxInTableRow(1).props('disabled')).toBe(false);
        });

        it('disables selectbox (and other interactive elements in table row) when graphql mutation is in progress', async () => {
          createComponent();

          await waitForPromises();

          await findComboboxInTableRow(0).setValue(accessLevelValueOwner);

          expect(findComboboxInTableRow(0).props('disabled')).toBe(true);
          expect(findTableRowButtonDelete(0).props('disabled')).toBe(true);

          await waitForPromises();

          expect(findComboboxInTableRow(1).props('disabled')).toBe(false);
          expect(findTableRowButtonDelete(1).props('disabled')).toBe(false);
        });

        it('handles erroneous graphql mutation', async () => {
          const updateProtectionRuleMutationResolver = jest
            .fn()
            .mockRejectedValue(new Error('error'));

          createComponent({ updateProtectionRuleMutationResolver });

          await waitForPromises();

          await findComboboxInTableRow(0).setValue(accessLevelValueOwner);

          await waitForPromises();

          expect(findAlert().isVisible()).toBe(true);
          expect(findAlert().text()).toBe('error');
        });

        it('handles graphql mutation with error response', async () => {
          const serverErrorMessage = 'Server error message';
          const updateProtectionRuleMutationResolver = jest.fn().mockResolvedValue(
            updatePackagesProtectionRuleMutationPayload({
              packageProtectionRule: null,
              errors: [serverErrorMessage],
            }),
          );

          createComponent({ updateProtectionRuleMutationResolver });

          await waitForPromises();

          await findComboboxInTableRow(0).setValue(accessLevelValueOwner);

          await waitForPromises();

          expect(findAlert().isVisible()).toBe(true);
          expect(findAlert().text()).toBe(serverErrorMessage);
        });

        it('shows a toast with success message', async () => {
          createComponent();

          await waitForPromises();

          await findComboboxInTableRow(0).setValue(accessLevelValueOwner);

          await waitForPromises();

          expect($toast.show).toHaveBeenCalledWith('Package protection rule updated.');
        });
      });
    });

    describe('column "Actions"', () => {
      describe('button "Delete"', () => {
        it('exists in table', async () => {
          createComponent();

          await waitForPromises();

          expect(findTableRowButtonDelete(0).exists()).toBe(true);
        });

        describe('when button is clicked', () => {
          it('renders the "delete container protection rule" confirmation modal', async () => {
            createComponent();

            await waitForPromises();

            await findTableRowButtonDelete(0).trigger('click');

            const modalId = getBinding(findTableRowButtonDelete(0).element, 'gl-modal');

            expect(findDeleteProtectionRuleConfirmationModal().props('modal-id')).toBe(modalId);
            expect(findDeleteProtectionRuleConfirmationModal().props('title')).toBe(
              'Delete package protection rule?',
            );
            expect(findDeleteProtectionRuleConfirmationModal().text()).toContain(
              'Users with at least the Developer role for this project will be able to publish, edit, and delete packages with this package name.',
            );
          });
        });
      });
    });
  });

  describe('modal "confirmation for delete action"', () => {
    const createComponentAndClickButtonDeleteInTableRow = async ({
      tableRowIndex = 0,
      deleteProtectionRuleMutationResolver = jest
        .fn()
        .mockResolvedValue(deletePackagesProtectionRuleMutationPayload()),
    } = {}) => {
      createComponent({ deleteProtectionRuleMutationResolver });

      await waitForPromises();

      findTableRowButtonDelete(tableRowIndex).trigger('click');
    };

    describe('when modal button "primary" clicked', () => {
      const clickOnModalPrimaryBtn = () =>
        findDeleteProtectionRuleConfirmationModal().vm.$emit('primary');

      it('disables the button when graphql mutation is executed', async () => {
        await createComponentAndClickButtonDeleteInTableRow();

        await clickOnModalPrimaryBtn();

        expect(findTableRowButtonDelete(0).props().disabled).toBe(true);

        expect(findTableRowButtonDelete(1).props().disabled).toBe(false);
      });

      it('sends graphql mutation', async () => {
        const deleteProtectionRuleMutationResolver = jest
          .fn()
          .mockResolvedValue(deletePackagesProtectionRuleMutationPayload());

        await createComponentAndClickButtonDeleteInTableRow({
          deleteProtectionRuleMutationResolver,
        });

        await clickOnModalPrimaryBtn();

        expect(deleteProtectionRuleMutationResolver).toHaveBeenCalledTimes(1);
        expect(deleteProtectionRuleMutationResolver).toHaveBeenCalledWith({
          input: { id: packagesProtectionRulesData[0].id },
        });
      });

      it('handles erroneous graphql mutation', async () => {
        const alertErrorMessage = 'Client error message';
        const deleteProtectionRuleMutationResolver = jest
          .fn()
          .mockRejectedValue(new Error(alertErrorMessage));

        await createComponentAndClickButtonDeleteInTableRow({
          deleteProtectionRuleMutationResolver,
        });

        await clickOnModalPrimaryBtn();

        await waitForPromises();

        expect(findAlert().isVisible()).toBe(true);
        expect(findAlert().text()).toBe(alertErrorMessage);
      });

      it('handles graphql mutation with error response', async () => {
        const alertErrorMessage = 'Server error message';
        const deleteProtectionRuleMutationResolver = jest.fn().mockResolvedValue({
          data: {
            deletePackagesProtectionRule: {
              packageProtectionRule: null,
              errors: [alertErrorMessage],
            },
          },
        });

        await createComponentAndClickButtonDeleteInTableRow({
          deleteProtectionRuleMutationResolver,
        });

        await clickOnModalPrimaryBtn();

        await waitForPromises();

        expect(findAlert().isVisible()).toBe(true);
        expect(findAlert().text()).toBe(alertErrorMessage);
      });

      it('refetches package protection rules after successful graphql mutation', async () => {
        const deleteProtectionRuleMutationResolver = jest
          .fn()
          .mockResolvedValue(deletePackagesProtectionRuleMutationPayload());

        const protectionRulesQueryResolver = jest
          .fn()
          .mockResolvedValue(packagesProtectionRuleQueryPayload());

        createComponent({
          protectionRulesQueryResolver,
          deleteProtectionRuleMutationResolver,
        });

        await waitForPromises();

        expect(protectionRulesQueryResolver).toHaveBeenCalledTimes(1);

        await findTableRowButtonDelete(0).trigger('click');

        await clickOnModalPrimaryBtn();

        await waitForPromises();

        expect(protectionRulesQueryResolver).toHaveBeenCalledTimes(2);
      });

      it('shows a toast with success message', async () => {
        await createComponentAndClickButtonDeleteInTableRow();

        await clickOnModalPrimaryBtn();

        await waitForPromises();

        expect($toast.show).toHaveBeenCalledWith('Package protection rule deleted.');
      });
    });
  });

  describe('button "Add protection rule"', () => {
    it('button exists', async () => {
      createComponent();

      await waitForPromises();

      expect(findAddProtectionRuleFormSubmitButton().isVisible()).toBe(true);
    });

    it('does not initially render form "add package protection"', async () => {
      createComponent();

      await waitForPromises();

      expect(findAddProtectionRuleFormSubmitButton().isVisible()).toBe(true);
      expect(findAddProtectionRuleForm().exists()).toBe(false);
    });

    describe('when button is clicked', () => {
      beforeEach(async () => {
        createComponent();

        await waitForPromises();

        await findAddProtectionRuleFormSubmitButton().trigger('click');
      });

      it('renders form "add package protection"', () => {
        expect(findAddProtectionRuleForm().isVisible()).toBe(true);
      });

      it('disables the button "add protection rule"', () => {
        expect(findAddProtectionRuleFormSubmitButton().attributes('disabled')).toBeDefined();
      });
    });
  });

  describe('form "add protection rule"', () => {
    let protectionRulesQueryResolver;

    beforeEach(async () => {
      protectionRulesQueryResolver = jest
        .fn()
        .mockResolvedValue(packagesProtectionRuleQueryPayload());

      createComponent({ protectionRulesQueryResolver });

      await waitForPromises();

      await findAddProtectionRuleFormSubmitButton().trigger('click');
    });

    it('handles event "submit"', async () => {
      await findAddProtectionRuleForm().vm.$emit('submit');

      expect(protectionRulesQueryResolver).toHaveBeenCalledTimes(2);

      expect(findAddProtectionRuleForm().exists()).toBe(false);
      expect(findAddProtectionRuleFormSubmitButton().attributes('disabled')).not.toBeDefined();
    });

    it('handles event "cancel"', async () => {
      await findAddProtectionRuleForm().vm.$emit('cancel');

      expect(protectionRulesQueryResolver).toHaveBeenCalledTimes(1);

      expect(findAddProtectionRuleForm().exists()).toBe(false);
      expect(findAddProtectionRuleFormSubmitButton().attributes()).not.toHaveProperty('disabled');
    });
  });

  describe('alert "errorMessage"', () => {
    const findAlertButtonDismiss = () => wrapper.findByRole('button', { name: /dismiss/i });

    it('renders alert and dismisses it correctly', async () => {
      const alertErrorMessage = 'Error message';
      createComponent({
        config: { data: () => ({ alertErrorMessage }) },
      });

      await waitForPromises();

      expect(findAlert().isVisible()).toBe(true);
      expect(findAlert().text()).toBe(alertErrorMessage);

      await findAlertButtonDismiss().trigger('click');

      expect(findAlert().exists()).toBe(false);
    });
  });
});
