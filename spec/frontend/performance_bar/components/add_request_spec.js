import { mount } from '@vue/test-utils';
import { nextTick } from 'vue';
import { GlForm, GlFormInput, GlButton } from '@gitlab/ui';
import AddRequest from '~/performance_bar/components/add_request.vue';

describe('add request form', () => {
  let wrapper;

  const findGlForm = () => wrapper.findComponent(GlForm);
  const findGlFormInput = () => wrapper.findComponent(GlFormInput);
  const findGlButton = () => wrapper.findComponent(GlButton);

  beforeEach(() => {
    wrapper = mount(AddRequest);
  });

  it('hides the input on load', () => {
    expect(findGlFormInput().exists()).toBe(false);
  });

  describe('when clicking the button', () => {
    beforeEach(async () => {
      findGlButton().trigger('click');
      await nextTick();
    });

    it('shows the form', () => {
      expect(findGlFormInput().exists()).toBe(true);
    });

    describe('when pressing escape', () => {
      beforeEach(async () => {
        findGlFormInput().trigger('keyup.esc');
        await nextTick();
      });

      it('hides the input', () => {
        expect(findGlFormInput().exists()).toBe(false);
      });
    });

    describe('when submitting the form using keyup.enter', () => {
      beforeEach(async () => {
        findGlFormInput().setValue('http://gitlab.example.com/users/root/calendar.json');
        await nextTick();
        findGlFormInput().trigger('keyup.enter');
        await nextTick();
      });

      it('no event is emitted emits an event to add the request', () => {
        expect(wrapper.emitted()['add-request']).toBeUndefined();
      });

      it('does not hide the input', () => {
        expect(findGlFormInput().exists()).toBe(true);
      });
    });

    describe('when submmitting the form button using click', () => {
      const requestUrl = 'http://gitlab.example.com/users/root/calendar.json';

      beforeEach(async () => {
        await findGlFormInput().setValue(requestUrl);
        await findGlForm().trigger('submit.prevent');
        await nextTick();
      });

      it('emits an "add-request" event with the input value', () => {
        expect(wrapper.emitted('add-request')).toBeInstanceOf(Array);
        expect(wrapper.emitted('add-request')[0][0]).toBe(requestUrl);
      });

      it('hides it and clears the input', async () => {
        expect(findGlFormInput().exists()).toBe(false);
        findGlButton().trigger('click');
        await nextTick();
        expect(findGlFormInput().text()).toEqual('');
      });
    });
  });
});
