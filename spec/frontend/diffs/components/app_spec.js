import { GlLoadingIcon, GlPagination } from '@gitlab/ui';
import { shallowMount } from '@vue/test-utils';
import MockAdapter from 'axios-mock-adapter';
import Mousetrap from 'mousetrap';
import { nextTick } from 'vue';
import setWindowLocation from 'helpers/set_window_location_helper';
import { TEST_HOST } from 'spec/test_constants';
import App from '~/diffs/components/app.vue';
import CommitWidget from '~/diffs/components/commit_widget.vue';
import CompareVersions from '~/diffs/components/compare_versions.vue';
import DiffFile from '~/diffs/components/diff_file.vue';
import NoChanges from '~/diffs/components/no_changes.vue';
import findingsDrawer from '~/diffs/components/shared/findings_drawer.vue';
import TreeList from '~/diffs/components/tree_list.vue';

import CollapsedFilesWarning from '~/diffs/components/collapsed_files_warning.vue';
import HiddenFilesWarning from '~/diffs/components/hidden_files_warning.vue';

import axios from '~/lib/utils/axios_utils';
import { HTTP_STATUS_OK } from '~/lib/utils/http_status';
import * as urlUtils from '~/lib/utils/url_utility';
import { stubPerformanceWebAPI } from 'helpers/performance';
import store from '~/mr_notes/stores';

const TEST_ENDPOINT = `${TEST_HOST}/diff/endpoint`;
const COMMIT_URL = `${TEST_HOST}/COMMIT/OLD`;
const UPDATED_COMMIT_URL = `${TEST_HOST}/COMMIT/NEW`;

jest.mock('~/mr_notes/stores', () => jest.requireActual('helpers/mocks/mr_notes/stores'));

function getCollapsedFilesWarning(wrapper) {
  return wrapper.findComponent(CollapsedFilesWarning);
}

describe('diffs/components/app', () => {
  const oldMrTabs = window.mrTabs;
  let wrapper;
  let mock;

  beforeEach(() => {
    store.reset();

    store.state.diffs.isLoading = false;
    store.state.diffs.isTreeLoaded = true;

    store.getters.getNoteableData = {
      current_user: {
        can_create_note: true,
      },
    };
    store.getters.isNotesFetched = false;
    store.getters['diffs/flatBlobsList'] = [];
    store.getters['diffs/isBatchLoading'] = false;
    store.getters['diffs/isBatchLoadingError'] = false;
    store.getters['diffs/whichCollapsedTypes'] = { any: false };
  });

  const defaultProps = {
    endpoint: TEST_ENDPOINT,
    endpointMetadata: `${TEST_HOST}/diff/endpointMetadata`,
    endpointBatch: `${TEST_HOST}/diff/endpointBatch`,
    endpointDiffForPath: TEST_ENDPOINT,
    endpointCoverage: `${TEST_HOST}/diff/endpointCoverage`,
    endpointCodequality: '',
    projectPath: 'namespace/project',
    currentUser: {},
    changesEmptyStateIllustration: '',
    dismissEndpoint: '',
    showSuggestPopover: true,
    fileByFileUserPreference: false,
  };
  const defaultBaseConfig = {
    defaultSuggestionCommitMessage: '',
    dismissEndpoint: defaultProps.dismissEndpoint,
    endpoint: defaultProps.endpoint,
    endpointBatch: defaultProps.endpointBatch,
    endpointCoverage: defaultProps.endpointCoverage,
    endpointDiffForPath: defaultProps.endpointDiffForPath,
    endpointMetadata: defaultProps.endpointMetadata,
    endpointUpdateUser: '',
    mrReviews: {},
    projectPath: defaultProps.projectPath,
    showSuggestPopover: defaultProps.showSuggestPopover,
    viewDiffsFileByFile: false,
  };

  function createComponent({ props, provide = {} } = {}) {
    wrapper = shallowMount(App, {
      propsData: {
        ...defaultProps,
        ...props,
      },
      provide,
      mocks: {
        $store: store,
      },
    });
  }

  beforeEach(() => {
    stubPerformanceWebAPI();
    // setup globals (needed for component to mount :/)
    window.mrTabs = {
      resetViewContainer: jest.fn(),
    };
    window.mrTabs.expandViewContainer = jest.fn();
    mock = new MockAdapter(axios);
    mock.onGet(TEST_ENDPOINT).reply(HTTP_STATUS_OK, {});
  });

  afterEach(() => {
    // reset globals
    window.mrTabs = oldMrTabs;

    // reset component
    if (wrapper) {
      wrapper.destroy();
      wrapper = null;
    }

    mock.restore();
  });

  describe('fetch diff methods', () => {
    beforeEach(() => {
      jest.spyOn(window, 'requestIdleCallback').mockImplementation((fn) => fn());
      createComponent();
      return nextTick();
    });

    it('calls batch methods', async () => {
      wrapper.vm.fetchData(false);

      await nextTick();

      expect(store.dispatch).toHaveBeenCalledWith('diffs/setBaseConfig', defaultBaseConfig);
      expect(store.dispatch).toHaveBeenCalledWith('diffs/fetchDiffFilesMeta');
      expect(store.dispatch).toHaveBeenCalledWith('diffs/fetchDiffFilesBatch');
      expect(store.dispatch).toHaveBeenCalledWith('diffs/fetchCoverageFiles');
      expect(store.dispatch).toHaveBeenCalledWith('diffs/assignDiscussionsToDiff');
    });

    it('diff counter set after fetch', async () => {
      const diffFilesLength = 421337;
      store.dispatch.mockImplementation((action) => {
        if (action === 'diffs/fetchDiffFilesMeta') {
          return Promise.resolve({ real_size: diffFilesLength });
        }
        return new Promise(() => {});
      });

      wrapper.vm.fetchData(false);
      await nextTick();

      expect(store.dispatch).toHaveBeenCalledWith('diffs/fetchDiffFilesMeta');
      expect(wrapper.vm.diffFilesLength).toEqual(diffFilesLength);
    });
  });

  describe('codequality diff', () => {
    it('does not fetch code quality data on FOSS', async () => {
      createComponent();

      wrapper.vm.fetchData(false);

      expect(store.dispatch).not.toHaveBeenCalledWith('diffs/fetchCodequality');
    });
  });

  it('displays loading icon on loading', () => {
    store.state.diffs.isLoading = true;

    createComponent();

    expect(wrapper.findComponent(GlLoadingIcon).exists()).toBe(true);
  });

  it('displays loading icon on batch loading', () => {
    store.getters['diffs/isBatchLoading'] = true;
    createComponent();

    expect(wrapper.findComponent(GlLoadingIcon).exists()).toBe(true);
  });

  it('displays diffs container when not loading', () => {
    createComponent();

    expect(wrapper.findComponent(GlLoadingIcon).exists()).toBe(false);
    expect(wrapper.find('#diffs').exists()).toBe(true);
  });

  it('does not show commit info', () => {
    createComponent();

    expect(wrapper.find('.blob-commit-info').exists()).toBe(false);
  });

  describe('row highlighting', () => {
    beforeEach(() => {
      window.location.hash = 'ABC_123';
    });

    it('sets highlighted row if hash exists in location object', async () => {
      createComponent({
        props: { shouldShow: true },
      });

      // Component uses $nextTick so we wait until that has finished
      await nextTick();

      expect(store.dispatch).toHaveBeenCalledWith('diffs/setHighlightedRow', 'ABC_123');
    });
  });

  describe('resizable', () => {
    afterEach(() => {
      localStorage.removeItem('mr_tree_list_width');
    });

    it('sets initial width when no localStorage has been set', () => {
      createComponent();

      expect(wrapper.vm.treeWidth).toEqual(320);
    });

    it('sets initial width to localStorage size', () => {
      localStorage.setItem('mr_tree_list_width', '200');

      createComponent();

      expect(wrapper.vm.treeWidth).toEqual(200);
    });

    it('sets width of tree list', () => {
      store.getters['diffs/flatBlobsList'] = [{ type: 'blob', fileHash: '111', path: '111.js' }];
      store.getters['diffs/isVirtualScrollingEnabled'] = false;

      createComponent();

      expect(wrapper.find('.js-diff-tree-list').element.style.width).toEqual('320px');
    });
  });

  describe('empty state', () => {
    it('renders empty state when no diff files exist', () => {
      createComponent();

      expect(wrapper.findComponent(NoChanges).exists()).toBe(true);
    });

    it('does not render empty state when diff files exist', () => {
      const files = [{ type: 'blob', id: 1 }];
      store.state.diffs.diffFiles = files;
      store.getters['diffs/flatBlobsList'] = files;
      store.getters['diffs/isVirtualScrollingEnabled'] = true;

      createComponent();

      expect(wrapper.findComponent(NoChanges).exists()).toBe(false);
      expect(wrapper.findComponent({ name: 'DynamicScroller' }).props('items')).toBe(files);
    });
  });

  describe('keyboard shortcut navigation', () => {
    const dummyBlobs = [{ path: 'file 1' }, { path: 'file 2' }, { path: 'file 3' }];

    beforeEach(() => {
      store.getters['diffs/currentDiffIndex'] = 1;
      store.getters['diffs/flatBlobsList'] = dummyBlobs;
      store.getters['diffs/isVirtualScrollingEnabled'] = false;

      store.state.diffs.commit = { id: 'SHA123' };
    });

    describe('visible app', () => {
      beforeEach(async () => {
        createComponent({ props: { shouldShow: true } });
        await nextTick();
      });

      it.each`
        key    | name                         | args
        ${'['} | ${'scrollToFile'}            | ${{ path: dummyBlobs[0].path }}
        ${'k'} | ${'scrollToFile'}            | ${{ path: dummyBlobs[0].path }}
        ${']'} | ${'scrollToFile'}            | ${{ path: dummyBlobs[2].path }}
        ${'j'} | ${'scrollToFile'}            | ${{ path: dummyBlobs[2].path }}
        ${'x'} | ${'moveToNeighboringCommit'} | ${{ direction: 'previous' }}
        ${'c'} | ${'moveToNeighboringCommit'} | ${{ direction: 'next' }}
      `(
        'calls `$name()` with correct parameters whenever the "$key" key is pressed',
        ({ key, name, args }) => {
          expect(store.dispatch).not.toHaveBeenCalledWith(`diffs/${name}`);
          store.dispatch.mockClear(); // makes it easier to debug

          Mousetrap.trigger(key);

          expect(store.dispatch).toHaveBeenCalledWith(`diffs/${name}`, args);
        },
      );

      it.each`
        key    | name                         | allowed
        ${'d'} | ${'jumpToFile'}              | ${['[', ']', 'j', 'k']}
        ${'r'} | ${'moveToNeighboringCommit'} | ${['x', 'c']}
      `(
        `does not call \`$name()\` when a key that is not one of \`$allowed\` is pressed`,
        ({ key }) => {
          store.dispatch.mockClear();

          Mousetrap.trigger(key);

          expect(store.dispatch).not.toHaveBeenCalled();
        },
      );
    });

    describe('hidden app', () => {
      beforeEach(async () => {
        createComponent({ props: { shouldShow: false } });
        await nextTick();
        Mousetrap.reset();
      });

      it.each`
        key    | name
        ${'['} | ${'jumpToFile'}
        ${'k'} | ${'jumpToFile'}
        ${']'} | ${'jumpToFile'}
        ${'j'} | ${'jumpToFile'}
        ${'x'} | ${'moveToNeighboringCommit'}
        ${'c'} | ${'moveToNeighboringCommit'}
      `('stops calling `$name()` when the app is hidden', ({ key }) => {
        store.dispatch.mockClear();

        Mousetrap.trigger(key);

        expect(store.dispatch).not.toHaveBeenCalled();
      });
    });
  });

  describe('jumpToFile', () => {
    const dummyBlobs = [
      { type: 'blob', fileHash: '111', path: '111.js' },
      { type: 'blob', fileHash: '222', path: '222.js' },
      { type: 'blob', fileHash: '333', path: '333.js' },
    ];

    beforeEach(async () => {
      store.getters['diffs/flatBlobsList'] = dummyBlobs;
      store.getters['diffs/isVirtualScrollingEnabled'] = false;

      createComponent();
      await nextTick();

      store.dispatch.mockClear();
    });

    it('jumps to next and previous files in the list', () => {
      store.getters['diffs/currentDiffIndex'] = 1;
      wrapper.vm.jumpToFile(+1);
      expect(store.dispatch).toHaveBeenCalledWith('diffs/scrollToFile', {
        path: dummyBlobs[2].path,
      });
      store.dispatch.mockClear();

      wrapper.vm.jumpToFile(-1);
      expect(store.dispatch).toHaveBeenCalledWith('diffs/scrollToFile', {
        path: dummyBlobs[0].path,
      });
    });

    it('does not jump to previous file from the first one', () => {
      store.getters['diffs/currentDiffIndex'] = 0;

      wrapper.vm.jumpToFile(-1);

      expect(store.dispatch).not.toHaveBeenCalled();
    });

    it('does not jump to next file from the last one', () => {
      store.getters['diffs/currentDiffIndex'] = dummyBlobs.length - 1;

      wrapper.vm.jumpToFile(+1);

      expect(store.dispatch).not.toHaveBeenCalled();
    });
  });

  describe('commit watcher', () => {
    beforeEach(() => {
      setWindowLocation(COMMIT_URL);
      document.title = 'My Title';
      jest.spyOn(urlUtils, 'updateHistory');
    });

    it('when the commit changes and the app is not loading it should update the history, refetch the diff data, and update the view', async () => {
      store.state.diffs.commit = { id: 'OLD' };
      createComponent();

      store.state.diffs.commit = { id: 'NEW' };

      await nextTick();
      expect(urlUtils.updateHistory).toHaveBeenCalledWith({
        title: document.title,
        url: UPDATED_COMMIT_URL,
      });
      expect(store.dispatch).toHaveBeenCalledWith('diffs/setBaseConfig', defaultBaseConfig);
      expect(store.dispatch).toHaveBeenCalledWith('diffs/fetchDiffFilesMeta');
      expect(store.dispatch).toHaveBeenCalledWith('diffs/fetchDiffFilesBatch');
      expect(store.dispatch).toHaveBeenCalledWith('diffs/fetchCoverageFiles');
    });

    it.each`
      isLoading | oldSha   | newSha
      ${true}   | ${'OLD'} | ${'NEW'}
      ${false}  | ${'NEW'} | ${'NEW'}
    `(
      'given `{ "isLoading": $isLoading, "oldSha": "$oldSha", "newSha": "$newSha" }`, nothing should happen',
      async ({ isLoading, oldSha, newSha }) => {
        store.state.diffs.isLoading = isLoading;
        store.state.diffs.commit = { id: oldSha };
        createComponent();

        store.state.diffs.commit = { id: newSha };

        await nextTick();
        expect(urlUtils.updateHistory).not.toHaveBeenCalled();
        expect(store.dispatch).toHaveBeenCalledWith('diffs/setBaseConfig', defaultBaseConfig);
        expect(store.dispatch).not.toHaveBeenCalledWith('diffs/fetchDiffFilesMeta');
        expect(store.dispatch).not.toHaveBeenCalledWith('diffs/fetchDiffFilesBatch');
        expect(store.dispatch).not.toHaveBeenCalledWith('diffs/fetchCoverageFiles');
      },
    );
  });

  describe('diffs', () => {
    it('should render compare versions component', () => {
      createComponent();

      expect(wrapper.findComponent(CompareVersions).exists()).toBe(true);
      expect(wrapper.findComponent(CompareVersions).props()).toEqual(
        expect.objectContaining({
          diffFilesCountText: null,
        }),
      );
    });

    describe('warnings', () => {
      describe('hidden files', () => {
        it('should render hidden files warning if render overflow warning is present', () => {
          store.state.diffs.renderOverflowWarning = true;
          store.state.diffs.realSize = '5';
          store.state.diffs.plainDiffPath = 'plain diff path';
          store.state.diffs.emailPatchPath = 'email patch path';
          store.state.diffs.size = 1;

          createComponent();

          expect(wrapper.findComponent(HiddenFilesWarning).exists()).toBe(true);
          expect(wrapper.findComponent(HiddenFilesWarning).props()).toEqual(
            expect.objectContaining({
              total: '5',
              plainDiffPath: 'plain diff path',
              emailPatchPath: 'email patch path',
              visible: 1,
            }),
          );
        });
      });

      describe('collapsed files', () => {
        it('should render the collapsed files warning if there are any automatically collapsed files', () => {
          store.getters['diffs/whichCollapsedTypes'] = { automatic: true };

          createComponent();

          expect(getCollapsedFilesWarning(wrapper).exists()).toBe(true);
        });

        it('should not render the collapsed files warning if there are no automatically collapsed files', () => {
          store.getters['diffs/whichCollapsedTypes'] = { automatic: false };

          createComponent();

          expect(getCollapsedFilesWarning(wrapper).exists()).toBe(false);
        });
      });
    });

    it('should display commit widget if store has a commit', () => {
      store.state.diffs.commit = {
        author: 'John Doe',
      };

      createComponent();

      expect(wrapper.findComponent(CommitWidget).exists()).toBe(true);
    });

    it('should display diff file if there are diff files', () => {
      const files = [{ file_hash: '111', file_path: '111.js' }];
      store.state.diffs.diffFiles = files;
      store.getters['diffs/flatBlobsList'] = files;
      store.getters['diffs/isVirtualScrollingEnabled'] = true;

      createComponent();

      expect(wrapper.findComponent({ name: 'DynamicScroller' }).exists()).toBe(true);
      expect(wrapper.findComponent({ name: 'DynamicScroller' }).props('items')).toBe(files);
    });

    it("doesn't render tree list when no changes exist", () => {
      createComponent();

      expect(wrapper.findComponent(TreeList).exists()).toBe(false);
    });

    it('should render tree list', () => {
      store.getters['diffs/flatBlobsList'] = [{ type: 'blob', fileHash: '111', path: '111.js' }];
      store.getters['diffs/isVirtualScrollingEnabled'] = false;

      createComponent();

      expect(wrapper.findComponent(TreeList).exists()).toBe(true);
    });
  });

  describe('setTreeDisplay', () => {
    afterEach(() => {
      localStorage.removeItem('mr_tree_show');
    });

    it('calls setShowTreeList when only 1 file', () => {
      store.getters['diffs/flatBlobsList'] = [{ type: 'blob', fileHash: '123' }];
      store.getters['diffs/isVirtualScrollingEnabled'] = false;

      createComponent();
      wrapper.vm.setTreeDisplay();

      expect(store.dispatch).toHaveBeenCalledWith('diffs/setShowTreeList', {
        showTreeList: false,
        saving: false,
      });
    });

    it('calls setShowTreeList with true when more than 1 file is in tree entries map', () => {
      store.getters['diffs/flatBlobsList'] = [
        { type: 'blob', fileHash: '111', path: '111.js' },
        { type: 'blob', fileHash: '123', path: '123.js' },
      ];
      store.getters['diffs/isVirtualScrollingEnabled'] = false;

      createComponent();

      wrapper.vm.setTreeDisplay();

      expect(store.dispatch).toHaveBeenCalledWith('diffs/setShowTreeList', {
        showTreeList: true,
        saving: false,
      });
    });

    it.each`
      showTreeList
      ${true}
      ${false}
    `('calls setShowTreeList with localstorage $showTreeList', ({ showTreeList }) => {
      localStorage.setItem('mr_tree_show', showTreeList);

      createComponent();

      wrapper.vm.setTreeDisplay();

      expect(store.dispatch).toHaveBeenCalledWith('diffs/setShowTreeList', {
        showTreeList,
        saving: false,
      });
    });
  });

  describe('file-by-file', () => {
    beforeEach(() => {
      store.getters['diffs/flatBlobsList'] = [
        { type: 'blob', fileHash: '123' },
        { type: 'blob', fileHash: '312' },
      ];
      store.getters['diffs/isVirtualScrollingEnabled'] = false;
    });

    it('renders a single diff', async () => {
      store.state.diffs.diffFiles = [{ file_hash: '312' }];

      createComponent({ props: { fileByFileUserPreference: true } });
      await nextTick();

      expect(wrapper.findAllComponents(DiffFile).length).toBe(1);
    });

    describe('pagination', () => {
      const fileByFileNav = () => wrapper.find('[data-testid="file-by-file-navigation"]');
      const paginator = () => fileByFileNav().findComponent(GlPagination);

      beforeEach(() => {
        store.state.diffs.viewDiffsFileByFile = true;
      });

      it('sets previous button as disabled', async () => {
        store.getters['diffs/currentDiffIndex'] = 0;

        createComponent({ props: { fileByFileUserPreference: true } });
        await nextTick();

        expect(fileByFileNav().exists()).toBe(true);
        expect(paginator().attributes('prevpage')).toBe(undefined);
        expect(paginator().attributes('nextpage')).toBe('2');
      });

      it('sets next button as disabled', async () => {
        store.getters['diffs/currentDiffIndex'] = 1;

        createComponent({ props: { fileByFileUserPreference: true } });
        await nextTick();

        expect(fileByFileNav().exists()).toBe(true);
        expect(paginator().attributes('prevpage')).toBe('1');
        expect(paginator().attributes('nextpage')).toBe(undefined);
      });

      it("doesn't display when there's fewer than 2 files", async () => {
        store.getters['diffs/currentDiffIndex'] = 0;
        store.getters['diffs/flatBlobsList'] = [store.getters['diffs/flatBlobsList'][0]];

        createComponent({ props: { fileByFileUserPreference: true } });

        await nextTick();

        expect(fileByFileNav().exists()).toBe(false);
      });

      it.each`
        currentDiffIndex | targetFile
        ${0}             | ${2}
        ${1}             | ${1}
      `(
        'calls navigateToDiffFileIndex with $index when $link is clicked',
        async ({ currentDiffIndex, targetFile }) => {
          store.getters['diffs/currentDiffIndex'] = currentDiffIndex;
          createComponent({ props: { fileByFileUserPreference: true } });
          await nextTick();

          paginator().vm.$emit('input', targetFile);
          await nextTick();

          expect(store.dispatch).toHaveBeenCalledWith(
            'diffs/navigateToDiffFileIndex',
            targetFile - 1,
          );
        },
      );
    });
  });

  describe('findings-drawer', () => {
    it('does not render findings-drawer when codeQualityInlineDrawer flag is off', () => {
      createComponent();
      expect(wrapper.findComponent(findingsDrawer).exists()).toBe(false);
    });

    it('does render findings-drawer when codeQualityInlineDrawer flag is on', () => {
      store.getters['findingsDrawer/activeDrawer'] = {};
      createComponent({
        provide: {
          glFeatures: {
            codeQualityInlineDrawer: true,
          },
        },
      });
      expect(wrapper.findComponent(findingsDrawer).exists()).toBe(true);
    });
  });
});
