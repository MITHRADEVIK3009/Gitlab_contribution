import { mount } from '@vue/test-utils';
import { getDiffFileMock } from 'jest/diffs/mock_data/diff_file';
import DiffViewComponent from '~/diffs/components/diff_view.vue';
import store from '~/mr_notes/stores';

jest.mock('~/mr_notes/stores', () => jest.requireActual('helpers/mocks/mr_notes/stores'));

const diffFile = getDiffFileMock();

const createComponent = () =>
  mount(DiffViewComponent, {
    mocks: {
      $store: store,
    },
    propsData: {
      diffFile,
      diffLines: [],
    },
  });

describe('EE DiffView', () => {
  beforeEach(() => {
    store.reset();

    store.state.diffs.diffFiles = [diffFile];

    store.getters['diffs/commitId'] = null;
  });

  describe('when there is diff data for the file', () => {
    beforeEach(() => {
      store.state.diffs.codequalityDiff = {
        files: {
          [diffFile.file_path]: [
            { line: 1, description: 'Unexpected alert.', severity: 'minor' },
            {
              line: 3,
              description: 'Arrow function has too many statements (52). Maximum allowed is 30.',
              severity: 'minor',
            },
          ],
        },
      };
    });

    it('has the with-codequality class', () => {
      const wrapper = createComponent();
      expect(wrapper.classes('with-codequality')).toBe(true);
    });
  });

  describe('when there is no diff data for the file', () => {
    it('does not have the with-codequality class', () => {
      const wrapper = createComponent();
      expect(wrapper.classes('with-codequality')).toBe(false);
    });
  });
});
