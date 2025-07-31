import { createMockDirective } from 'helpers/vue_mock_directive';
import { mountExtended } from 'helpers/vue_test_utils_helper';
import WorkItemCsvExportModal from '~/work_items/components/work_items_csv_export_modal.vue';
import WorkItemListActions from '~/work_items/components/work_item_list_actions.vue';

describe('WorkItemListActions', () => {
  let wrapper;
  let glModalDirective;

  const workItemCount = 10;

  function createComponent(injectedProperties = {}, props = {}) {
    glModalDirective = jest.fn();
    return mountExtended(WorkItemListActions, {
      directives: {
        GlTooltip: createMockDirective('gl-tooltip'),
        glModal: {
          bind(_, { value }) {
            glModalDirective(value);
          },
        },
      },
      provide: {
        projectImportJiraPath: null,
        rssPath: null,
        calendarPath: null,
        ...injectedProperties,
      },
      propsData: {
        workItemCount,
        ...props,
      },
    });
  }

  const findDropdown = () => wrapper.findByTestId('work-items-list-more-actions-dropdown');
  const findExportButton = () => wrapper.findByTestId('export-as-csv-button');
  const findExportModal = () => wrapper.findComponent(WorkItemCsvExportModal);
  const findImportFromJiraLink = () => wrapper.findByTestId('import-from-jira-link');
  const findRssLink = () => wrapper.findByTestId('subscribe-rss');
  const findCalendarLink = () => wrapper.findByTestId('subscribe-calendar');

  describe('template', () => {
    describe('when the showExportButton=true', () => {
      beforeEach(() => {
        wrapper = createComponent({ showExportButton: true });
      });

      it('displays the export button', () => {
        expect(findExportButton().exists()).toBe(true);
      });

      it('renders the export modal', () => {
        expect(findExportModal().props()).toMatchObject({
          modalId: 'work-item-export-modal',
          workItemCount,
        });
      });

      it('opens the export modal', () => {
        findExportButton().trigger('click');

        expect(glModalDirective).toHaveBeenCalledWith('work-item-export-modal');
      });

      it('displays the dropdown', () => {
        expect(findDropdown().exists()).toBe(true);
      });
    });

    describe('when the showExportButton=false', () => {
      beforeEach(() => {
        wrapper = createComponent({ showExportButton: false });
      });

      it('does not display the export button', () => {
        expect(findExportButton().exists()).toBe(false);
      });

      it('does not render the export modal', () => {
        expect(findExportModal().exists()).toBe(false);
      });
    });

    describe('import from Jira', () => {
      const projectImportJiraPath = 'gitlab-org/gitlab-test/-/import/jira';

      describe('when projectImportJiraPath is provided', () => {
        beforeEach(() => {
          wrapper = createComponent({ projectImportJiraPath });
        });

        it('renders the dropdown', () => {
          expect(findDropdown().exists()).toBe(true);
        });

        it('renders the import from Jira dropdown item', () => {
          expect(findImportFromJiraLink().exists()).toBe(true);
          expect(findImportFromJiraLink().props('item').href).toBe(projectImportJiraPath);
        });
      });

      describe('when projectImportJiraPath is not provided', () => {
        beforeEach(() => {
          wrapper = createComponent();
        });

        it('does not render the dropdown if no other paths are provided', () => {
          expect(findDropdown().exists()).toBe(false);
        });
      });
    });

    describe('subscribe dropdown options', () => {
      const rssPath = '/rss/path';
      const calendarPath = '/calendar/path';

      beforeEach(() => {
        wrapper = createComponent({ rssPath, calendarPath });
      });

      it('renders the dropdown when rssPath or calendarPath is provided', () => {
        expect(findDropdown().exists()).toBe(true);
      });

      it('renders the RSS link with the correct href', () => {
        expect(findRssLink().exists()).toBe(true);
        expect(findRssLink().attributes('href')).toBe(rssPath);
      });

      it('renders the Calendar link with the correct href', () => {
        expect(findCalendarLink().exists()).toBe(true);
        expect(findCalendarLink().attributes('href')).toBe(calendarPath);
      });
    });
  });
});
