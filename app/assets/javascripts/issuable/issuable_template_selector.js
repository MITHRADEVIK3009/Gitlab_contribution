import $ from 'jquery';
import LegacyTemplateSelector from '~/blob/legacy_template_selector';
import { __ } from '~/locale';
import { setUrlParams, updateHistory } from '~/lib/utils/url_utility';
import Api from '../api';

export default class IssuableTemplateSelector extends LegacyTemplateSelector {
  constructor(...args) {
    super(...args);

    this.projectId = this.dropdown.data('projectId');
    this.issuableType = this.$dropdownContainer.data('issuableType');
    this.titleInput = $(`#${this.issuableType.slice(0, -1)}_title`);
    this.templateWarningEl = $('.js-issuable-template-warning');
    this.warnTemplateOverride = args[0].warnTemplateOverride;
    this.currentTemplateTitle = '';

    const initialQuery = {
      name: this.dropdown.data('selected'),
    };

    // Only use the default template if we don't have description data from autosave
    if (!initialQuery.name && this.dropdown.data('default') && !this.editor.getValue().length) {
      initialQuery.name = this.dropdown.data('default');
    }

    if (initialQuery.name) {
      this.requestFile(initialQuery);
      this.setToggleText(initialQuery.name);
    }

    $('.reset-template', this.dropdown.parent()).on('click', () => {
      this.titleInput.val(this.currentTemplateTitle);
      this.setInputValueToTemplateContent();
    });

    $('.no-template', this.dropdown.parent()).on('click', () => {
      this.reset();
    });

    this.templateWarningEl.find('.js-close-btn').on('click', () => {
      // Explicitly check against 0 value
      if (this.previousSelectedIndex !== undefined) {
        this.dropdown.data('deprecatedJQueryDropdown').selectRowAtIndex(this.previousSelectedIndex);
      } else {
        this.reset();
      }

      this.templateWarningEl.addClass('hidden');
    });

    this.templateWarningEl.find('.js-override-template').on('click', () => {
      this.requestFile(this.overridingTemplate);
      this.setSelectedIndex();

      this.templateWarningEl.addClass('hidden');
      this.overridingTemplate = null;
    });
  }

  reset() {
    if (this.currentTemplate) {
      this.currentTemplate.content = '';
    }

    this.currentTemplateTitle = '';
    this.titleInput.val(IssuableTemplateSelector.getTitleFromUrl());
    this.setInputValueToTemplateContent();
    this.setToggleText(__('Choose a template'));
    this.previousSelectedIndex = null;

    updateHistory({
      url: setUrlParams({ issuable_template: null }),
      replace: true,
    });
  }

  setToggleText(text) {
    $('.dropdown-toggle-text', this.dropdown).text(text);
  }

  setSelectedIndex() {
    this.previousSelectedIndex = this.dropdown.data('deprecatedJQueryDropdown').selectedIndex;
  }

  onDropdownClicked(query) {
    const content = this.getEditorContent();
    const titleInputValue = this.titleInput.val();
    const isContentUnchanged =
      (content === '' || (this.currentTemplate && content === this.currentTemplate.content)) &&
      (titleInputValue === '' ||
        this.currentTemplateTitle === titleInputValue ||
        this.currentTemplateTitle === IssuableTemplateSelector.getTitleFromUrl());

    if (!this.warnTemplateOverride || isContentUnchanged) {
      super.onDropdownClicked(query);
      this.setSelectedIndex();

      return;
    }

    this.overridingTemplate = query.selectedObj;
    this.templateWarningEl.removeClass('hidden');
  }

  requestFile(query) {
    const callback = (currentTemplate) => {
      this.currentTemplate = currentTemplate;
      this.stopLoadingSpinner();
      this.setInputValueToTemplateContent();
      this.initialTemplateLoaded = true;

      // Update URL with template param when template is selected
      if (this.currentTemplate?.name) {
        updateHistory({
          url: setUrlParams({ issuable_template: encodeURIComponent(this.currentTemplate.name) }),
          replace: true,
        });
      }
    };

    this.startLoadingSpinner();

    Api.projectTemplate(
      this.projectId,
      this.issuableType,
      query.name,
      { source_template_project_id: query.project_id },
      callback,
    );
  }

  setInputValueToTemplateContent() {
    this.setTitleToTemplate();

    // `this.setEditorContent` sets the value of the description input field
    // to the content of the template selected.
    if (this.titleInput.val() === '') {
      // If the title has not yet been set, focus the title input and
      // skip focusing the description input by setting `true` as the
      // `skipFocus` option to `setEditorContent`.
      this.setEditorContent(this.currentTemplate, { skipFocus: true });
      this.titleInput.focus();
    } else {
      this.setEditorContent(this.currentTemplate, { skipFocus: false });
    }
  }

  static parseTitleFromDescription(lines) {
    const titleRegex = /\/title (.*)/;
    for (let lineNumber = 0; lineNumber < lines.length; lineNumber += 1) {
      const line = lines[lineNumber];
      const match = line.trim().match(titleRegex);
      if (match) {
        return { lineNumber, title: match[1] };
      }
    }
    return null;
  }

  setTitleToTemplate() {
    if (!this.currentTemplate) return;
    const lines = this.currentTemplate.content.replace('\r\n', '\n').split('\n');
    const parsed = IssuableTemplateSelector.parseTitleFromDescription(lines);
    this.currentTemplateTitle = '';
    if (!parsed) return;

    const { lineNumber, title } = parsed;
    lines.splice(lineNumber, 1);
    this.currentTemplate.content = lines.join('\n');
    this.currentTemplateTitle = title;
    if (this.initialTemplateLoaded || !this.titleInput.val()) {
      this.titleInput.val(title);
    }
  }

  static getTitleFromUrl() {
    const urlParams = new URLSearchParams(window.location.search);
    return urlParams.get('issue[title]');
  }
}
