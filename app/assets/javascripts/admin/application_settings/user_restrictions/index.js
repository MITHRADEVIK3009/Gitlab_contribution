import Vue from 'vue';
import { parseRailsFormFields } from '~/lib/utils/forms';
import UserRestrictions from './components/user_restrictions.vue';

export const initUserRestrictions = () => {
  const elements = document.querySelectorAll('.js-user-restrictions');

  if (!elements.length) {
    return;
  }

  elements.forEach((element) => {
    const fields = parseRailsFormFields(element);

    return new Vue({
      el: element,
      provide: {
        fields,
      },
      render(h) {
        return h(UserRestrictions);
      },
    });
  });
};

