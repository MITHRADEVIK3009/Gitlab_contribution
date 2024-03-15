import Vue from 'vue';
import ProfileBetaParticipation from './components/beta_participation.vue';

export default () => {
  const el = document.getElementById('js-profile-beta-program-app');
  if (!el) return false;

  const dataset = { ...el.dataset }
  dataset.betaProgram = JSON.parse(dataset.betaProgram)

  return new Vue({
    el,
    name: 'ProfileBetaProgramApp',
    provide: dataset,
    render: (createElement) => createElement(ProfileBetaParticipation),
  });
};
