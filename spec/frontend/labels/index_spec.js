import { initLabels } from '~/labels/index';
import eventHub, { EVENT_ARCHIVE_LABEL_SUCCESS } from '~/labels/event_hub';
import { setHTMLFixture, resetHTMLFixture } from 'helpers/fixtures';

describe('Labels index', () => {
  let prioritizedLabelsContainer;
  let otherLabelsContainer;
  let prioritizedEmptyState;

  beforeEach(() => {
    setHTMLFixture(`
      <div class="labels-container">
        <div class="prioritized-labels">
          <div class="crud-count">
            <span>2</span>
          </div>
          <ul class="js-prioritized-labels">
            <li class="js-label-list-item" data-id="1">Priority Label 1</li>
            <li class="js-label-list-item" data-id="2">Priority Label 2</li>
          </ul>
          <div id="js-priority-labels-empty-state" class="hidden">No priority labels</div>
        </div>
        <div class="other-labels">
          <div class="crud-count">
            <span>3</span>
          </div>
          <ul class="js-other-labels">
            <li class="js-label-list-item" data-id="3">Other Label 1</li>
            <li class="js-label-list-item" data-id="4">Other Label 2</li>
            <li class="js-label-list-item" data-id="5">Other Label 3</li>
          </ul>
        </div>
        <span class="js-labels-count">3</span>
      </div>
    `);

    prioritizedLabelsContainer = document.querySelector('.prioritized-labels');
    otherLabelsContainer = document.querySelector('.other-labels');
    prioritizedEmptyState = document.querySelector('#js-priority-labels-empty-state');

    window.gon = { features: { labelsArchive: true } };

    jest.spyOn(eventHub, '$on');
  });

  afterEach(() => {
    resetHTMLFixture();
    jest.restoreAllMocks();
  });

  describe('initLabels', () => {
    it('registers EVENT_ARCHIVE_LABEL_SUCCESS event listener when labelsArchive feature is enabled', () => {
      initLabels();

      expect(eventHub.$on).toHaveBeenCalledWith(EVENT_ARCHIVE_LABEL_SUCCESS, expect.any(Function));
    });

    it('does not register EVENT_ARCHIVE_LABEL_SUCCESS event listener when labelsArchive feature is disabled', () => {
      window.gon.features.labelsArchive = false;

      initLabels();

      expect(eventHub.$on).not.toHaveBeenCalledWith(
        EVENT_ARCHIVE_LABEL_SUCCESS,
        expect.any(Function),
      );
    });

    describe('removeLabelSuccessCallback', () => {
      beforeEach(() => {
        initLabels();
      });

      it('hides the archived label element', () => {
        const labelElement = document.querySelector('[data-id="1"]');
        expect(labelElement.classList.contains('!gl-hidden')).toBe(false);

        eventHub.$emit(EVENT_ARCHIVE_LABEL_SUCCESS, '1');

        expect(labelElement.classList.contains('!gl-hidden')).toBe(true);
      });

      it('updates prioritized labels count when a prioritized label is archived', () => {
        const prioritizedCountElement = prioritizedLabelsContainer.querySelector(
          '.crud-count span:last-child',
        );
        expect(prioritizedCountElement.textContent).toBe('2');

        eventHub.$emit(EVENT_ARCHIVE_LABEL_SUCCESS, '1');

        expect(prioritizedCountElement.textContent).toBe('1');
      });

      it('updates other labels count when an other label is archived', () => {
        const otherCountElement = otherLabelsContainer.querySelector('.crud-count span:last-child');
        expect(otherCountElement.textContent).toBe('3');

        eventHub.$emit(EVENT_ARCHIVE_LABEL_SUCCESS, '3');

        expect(otherCountElement.textContent).toBe('2');
      });

      it('shows prioritized empty state when all prioritized labels are archived', () => {
        expect(prioritizedEmptyState.classList.contains('hidden')).toBe(true);

        eventHub.$emit(EVENT_ARCHIVE_LABEL_SUCCESS, '1');
        eventHub.$emit(EVENT_ARCHIVE_LABEL_SUCCESS, '2');

        expect(prioritizedEmptyState.classList.contains('hidden')).toBe(false);
      });

      it('does not show prioritized empty state when not all prioritized labels are archived', () => {
        expect(prioritizedEmptyState.classList.contains('hidden')).toBe(true);

        eventHub.$emit(EVENT_ARCHIVE_LABEL_SUCCESS, '1');

        expect(prioritizedEmptyState.classList.contains('hidden')).toBe(true);
      });
    });
  });
});
