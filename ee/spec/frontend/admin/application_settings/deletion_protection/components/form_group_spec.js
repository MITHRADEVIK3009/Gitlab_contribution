import { GlLink, GlButton } from '@gitlab/ui';
import { mountExtended } from 'helpers/vue_test_utils_helper';
import { helpPagePath } from '~/helpers/help_page_helper';
import FormGroup from 'ee/admin/application_settings/deletion_protection/components/form_group.vue';
import { I18N_DELETION_PROTECTION, DEL_ADJ_PERIOD_MIN_LIMIT_ERROR, DEL_ADJ_PERIOD_MAX_LIMIT_ERROR, DEL_ADJ_PERIOD_BLANK_OR_NAN_ERROR } from 'ee/admin/application_settings/deletion_protection/constants';
import { nextTick } from 'vue';

describe('Form group component', () => {
  let wrapper;

  const findGlLink = () => wrapper.findComponent(GlLink);
  const findDeletionAdjournedPeriodFormGroup = () =>  wrapper.findByTestId('deletion_adjourned_period_group');
  const findDeletionAdjournedPeriodInput = () => wrapper.findByTestId('deletion_adjourned_period');
  const findSubmitButton = () => wrapper.findComponent(GlButton);

  const createComponent = ({ props = {}, provide = {} } = {}) => {
    wrapper = mountExtended(FormGroup, {
      propsData: {
        deletionAdjournedPeriod: 7,
        ...props,
      },
      provide,
    });
  };

  beforeEach(() => {
    createComponent();
  });

  it('renders an input for setting the deletion adjourned period', () => {
    expect(
      wrapper.findByLabelText(I18N_DELETION_PROTECTION.label, { exact: false }).attributes(),
    ).toMatchObject({
      name: 'application_setting[deletion_adjourned_period]',
      type: 'number',
      min: '1',
      max: '90',
    });
  });

  it('displays the help text', () => {
    expect(wrapper.findByText(I18N_DELETION_PROTECTION.helpText).exists()).toBe(true);
  });

  it('displays the help link', () => {
    expect(findGlLink().text()).toContain(I18N_DELETION_PROTECTION.learnMore);
    expect(findGlLink().attributes('href')).toBe(
      helpPagePath('administration/settings/visibility_and_access_controls', {
        anchor: 'delayed-project-deletion',
      }),
    );
  });

  it.each`
  value      | valid    | errorMessage
  ${'10'}    | ${true}  | ${''}
  ${'91'} | ${false} | ${DEL_ADJ_PERIOD_MAX_LIMIT_ERROR}
  ${'-1'}    | ${false} | ${DEL_ADJ_PERIOD_MIN_LIMIT_ERROR}
`(
  'when the input has a value of $value, then its validity should be $valid',
  async ({ value, valid, errorMessage }) => {
    findDeletionAdjournedPeriodInput().vm.$emit('input', value);
    findDeletionAdjournedPeriodInput().vm.$emit('blur');

    await nextTick();

    const expectedState = !valid ? 'true' : undefined;
    const expectedMsg = !valid;

    expect(findDeletionAdjournedPeriodInput().attributes('aria-invalid')).toBe(expectedState);

    if(expectedMsg){
      expect(wrapper.findByText(errorMessage).exists()).toBe(expectedMsg)
    }
    // console.log(wrapper.element.outerHTML);

  },
);

});
