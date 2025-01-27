export default (initialState) => ({
  apiEndpointUrl: null,
  badgeInAddForm: {},
  badgeInEditForm: {},
  badgeInModal: null,
  badges: [],
  renderedBadge: null,
  isEditing: false,
  isLoading: false,
  isRendering: false,
  isSaving: false,
  ...initialState,
});
