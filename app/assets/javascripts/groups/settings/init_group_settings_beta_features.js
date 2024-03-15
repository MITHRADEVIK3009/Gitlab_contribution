import Vue from 'vue';
import GroupSettingsBetaFeatures from './components/beta_features.vue';

export const initGroupSettingsBetaFeatures = () => {
  const el = document.getElementById('js-beta-features-settings');
  if (!el) return false;

  const dataset = { ...el.dataset }
  dataset.betaProgram = JSON.parse(dataset.betaProgram)

  return new Vue({
    el,
    name: 'GroupBetaProgramApp',
    provide: dataset,
    render: (createElement) => createElement(GroupSettingsBetaFeatures),
  });
};
