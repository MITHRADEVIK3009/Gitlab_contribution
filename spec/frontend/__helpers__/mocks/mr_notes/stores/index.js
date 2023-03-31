import { Store } from 'vuex-mock-store';
import createBatchCommentsState from '~/batch_comments/stores/modules/batch_comments/state';
import createDiffState from 'ee_else_ce/diffs/store/modules/diff_state';
import createNotesState from '~/notes/stores/state';
import createDrawerState from '~/mr_notes/stores/drawer/state';

const store = new Store({
  state: {
    batchComments: createBatchCommentsState(),
    diffs: createDiffState(),
    findingsDrawer: createDrawerState(),
    notes: createNotesState(),
  },
  spy: {
    create: (handler) => jest.fn(handler).mockImplementation(() => Promise.resolve()),
  },
});

export default store;
