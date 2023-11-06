import { s__ } from '~/locale';

export const COLOR_WIDGET_COLOR = s__('ColorWidget|Color');

export const DEFAULT_COLOR = { text: s__('SuggestedColors|Blue'), value: '#1068bf' };

export const ISSUABLE_COLORS = [
  DEFAULT_COLOR,
  {
    text: s__('SuggestedColors|Green'),
    value: '#217645',
  },
  {
    text: s__('SuggestedColors|Red'),
    value: '#c91c00',
  },
  {
    text: s__('SuggestedColors|Orange'),
    value: '#9e5400',
  },
  {
    text: s__('SuggestedColors|Purple'),
    value: '#694cc0',
  },
];
