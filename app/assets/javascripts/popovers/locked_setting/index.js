import Vue from 'vue';
import LockedSettingPopovers from './components/locked_setting_popovers.vue';

export const initLockedSettingPopovers = () => {
  const el = document.querySelector('.js-locked-setting-popovers');

  if (!el) return false;

  return new Vue({
    el,
    render(createElement) {
      return createElement(LockedSettingPopovers);
    },
  });
};
