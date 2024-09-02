import Vue from 'vue';
import Translate from '~/vue_shared/translate';
import SigningTokenApp from './components/signing_token_app.vue';

Vue.use(Translate);

/**
 * Initializes the Signing Token App.
 *
 * @param {string} selector - The CSS selector for the target container element.
 * @returns {Vue|null} - A new Vue instance if the element is found, otherwise null.
 */
export const initSigningTokenApp = (selector) => {
  const el = document.querySelector(selector);

  if (!el) {
    return null;
  }

  const {
    initializeSigningToken: initializeSigningTokenString,
    existingSigningToken,
    paramName,
  } = el.dataset;
  const initializeSigningToken = initializeSigningTokenString === 'true';

  return new Vue({
    el,
    render(createElement) {
      return createElement(SigningTokenApp, {
        props: {
          initializeSigningToken,
          existingSigningToken,
          paramName,
        },
      });
    },
  });
};
