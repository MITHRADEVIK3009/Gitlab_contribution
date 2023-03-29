import { getCookie, parseBoolean } from '~/lib/utils/common_utils';
import { getParameterValues } from '~/lib/utils/url_utility';
import {
  INLINE_DIFF_VIEW_TYPE,
  DIFF_VIEW_COOKIE_NAME,
  DIFFS_APP_ELEMENT_ID,
} from '../../constants';
import { getDerivedMergeRequestInformation } from '../../utils/merge_request';
import { getReviewsForMergeRequest } from '../../utils/file_reviews';

const getViewTypeFromQueryString = () => getParameterValues('view')[0];

const viewTypeFromCookie = getCookie(DIFF_VIEW_COOKIE_NAME);
const defaultViewType = INLINE_DIFF_VIEW_TYPE;

export default () => {
  const el = document.getElementById(DIFFS_APP_ELEMENT_ID);
  if (!el) {
    // eslint-disable-next-line @gitlab/require-i18n-strings
    throw new Error('Store cannot be initialized without diffs app element!');
  }

  const { dataset } = el;
  const {
    defaultSuggestionCommitMessage = '',
    dismissEndpoint = '',
    endpoint,
    endpointBatch,
    endpointCoverage,
    endpointDiffForPath = '',
    endpointMetadata,
    projectPath,
    updateCurrentUserPath: endpointUpdateUser = '',
  } = dataset;

  const showSuggestPopover = parseBoolean(dataset.showSuggestPopover);
  const viewDiffsFileByFile = parseBoolean(dataset.fileByFileDefault);

  const { mrPath } = getDerivedMergeRequestInformation({ endpoint });
  const mrReviews = getReviewsForMergeRequest(mrPath);
  const viewedDiffFileIds = Object.fromEntries(
    Array.from(new Set(Object.values(mrReviews).flat())).map((id) => [
      id.replace(/^hash:/, ''),
      true,
    ]),
  );

  return {
    isLoading: true,
    isTreeLoaded: false,
    batchLoadingState: null,
    retrievingBatches: false,
    addedLines: null,
    removedLines: null,
    endpoint,
    endpointBatch,
    endpointCoverage,
    endpointMetadata,
    endpointUpdateUser,
    endpointDiffForPath,
    basePath: '',
    commit: null,
    startVersion: null, // Null unless a target diff is selected for comparison that is not the "base" diff
    diffFiles: [],
    coverageFiles: {},
    coverageLoaded: false,
    mergeRequestDiffs: [],
    mergeRequestDiff: null,
    diffViewType: getViewTypeFromQueryString() || viewTypeFromCookie || defaultViewType,
    tree: [],
    treeEntries: {},
    showTreeList: true,
    currentDiffFileId: '',
    projectPath,
    viewedDiffFileIds,
    commentForms: [],
    highlightedRow: null,
    renderTreeList: true,
    showWhitespace: true,
    viewDiffsFileByFile,
    fileFinderVisible: false,
    dismissEndpoint,
    showSuggestPopover,
    defaultSuggestionCommitMessage,
    mrReviews,
    latestDiff: true,
    disableVirtualScroller: false,
  };
};
