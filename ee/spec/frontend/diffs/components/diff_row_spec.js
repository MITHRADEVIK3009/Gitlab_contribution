import { shallowMount } from '@vue/test-utils';
import DiffRow from '~/diffs/components/diff_row.vue';
import store from '~/mr_notes/stores';

jest.mock('~/mr_notes/stores', () => jest.requireActual('helpers/mocks/mr_notes/stores'));

describe('EE DiffRow', () => {
  let wrapper;

  const findIcon = () => wrapper.find('[data-testid="codeQualityIcon"]');

  const defaultProps = {
    fileHash: 'abc',
    filePath: 'abc',
    line: {},
    index: 0,
    isHighlighted: false,
    fileLineCoverage: () => ({}),
  };

  const createComponent = ({ props }) => {
    wrapper = shallowMount(DiffRow, {
      propsData: { ...defaultProps, ...props },
      mocks: {
        $store: store,
      },
      listeners: {
        enterdragging: () => {},
        stopdragging: () => {},
        showCommentForm: () => {},
        setHighlightedRow: () => {},
      },
    });
  };

  beforeEach(() => {
    store.reset();
    store.getters.isLoggedIn = jest.fn().mockReturnValue(true);
  });

  afterEach(() => {
    Object.values(DiffRow).forEach(({ cache }) => {
      if (cache) {
        cache.clear();
      }
    });
  });

  describe('with a new code quality violation', () => {
    beforeEach(() => {
      createComponent({
        props: { line: { right: { codequality: [{ severity: 'critical' }] } } },
      });
    });

    it('shows code quality gutter icon', () => {
      expect(findIcon().exists()).toBe(true);
    });
  });

  describe('with no new code quality violations', () => {
    beforeEach(() => {
      createComponent({
        props: { line: { right: { codequality: [] } } },
      });
    });

    it('does not show code quality gutter icon', () => {
      expect(findIcon().exists()).toBe(false);
    });
  });
});
