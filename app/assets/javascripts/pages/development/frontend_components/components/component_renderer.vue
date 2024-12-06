<script>
import { s__ } from '~/locale';
// Localization helpers
const componentMapping = {
  components__request_warning: () =>
    import('../../../../performance_bar/components/request_warning.vue'),
  components__notifications_dropdown_item: () =>
    import('../../../../notifications/components/notifications_dropdown_item.vue'),
  filtered_search_bar__filtered_search_bar_root: () =>
    import('../../../../vue_shared/components/filtered_search_bar/filtered_search_bar_root.vue'),
  components__filtered_search_and_sort: () =>
    import('../../../../groups_projects/components/filtered_search_and_sort.vue'),
  components__app: () => import('../../../../members/components/app.vue'),
  components__hand_raise_lead_modal: () =>
    import(
      '../../../../../../../ee/app/assets/javascripts/hand_raise_leads/hand_raise_lead/components/hand_raise_lead_modal.vue'
    ),
  components__item_type_icon: () => import('../../../../groups/components/item_type_icon.vue'),
  components__project_avatar: () => import('../../../../vue_shared/components/project_avatar.vue'),
  components__visibility_icon: () =>
    import('../../../../vue_shared/components/visibility_icon.vue'),
  components__item_stats_value: () => import('../../../../groups/components/item_stats_value.vue'),
  components__time_ago_tooltip: () =>
    import('../../../../vue_shared/components/time_ago_tooltip.vue'),
  components__invite_modal_base: () =>
    import(
      '../../../../../../../ee/app/assets/javascripts/invite_members/components/invite_modal_base.vue'
    ),
  components__invite_members_modal: () =>
    import('../../../../invite_members/components/invite_members_modal.vue'),
  components__brand_logo: () => import('../../../../super_sidebar/components/brand_logo.vue'),
  components__super_sidebar_toggle: () =>
    import('../../../../super_sidebar/components/super_sidebar_toggle.vue'),
  components__create_menu: () => import('../../../../super_sidebar/components/create_menu.vue'),
  components__user_menu: () => import('../../../../super_sidebar/components/user_menu.vue'),
  components__merge_request_menu: () =>
    import('../../../../super_sidebar/components/merge_request_menu.vue'),
  components__user_menu_profile_item: () =>
    import('../../../../super_sidebar/components/user_menu_profile_item.vue'),
  components__user_bar: () => import('../../../../super_sidebar/components/user_bar.vue'),
  components__counter: () => import('../../../../super_sidebar/components/counter.vue'),
  components__nav_item: () => import('../../../../super_sidebar/components/nav_item.vue'),
  components__nav_item_link: () => import('../../../../super_sidebar/components/nav_item_link.vue'),
  components__menu_section: () => import('../../../../super_sidebar/components/menu_section.vue'),
  components__help_center: () => import('../../../../super_sidebar/components/help_center.vue'),
  components__super_sidebar: () => import('../../../../super_sidebar/components/super_sidebar.vue'),
  set_status_modal__set_status_modal_wrapper: () =>
    import('../../../../set_status_modal/set_status_modal_wrapper.vue'),
  components__password_input: () =>
    import('../../../../authentication/password/components/password_input.vue'),
  components__performance_bar_app: () =>
    import('../../../../performance_bar/components/performance_bar_app.vue'),
  info_modal__info_app: () =>
    import('../../../../performance_bar/components/info_modal/info_app.vue'),
  components__detailed_metric: () =>
    import('../../../../performance_bar/components/detailed_metric.vue'),
  components__show: () => import('../../../../snippets/components/show.vue'),
  code_dropdown__code_dropdown_item: () =>
    import('../../../../vue_shared/components/code_dropdown/code_dropdown_item.vue'),
  code_dropdown__clone_code_dropdown: () =>
    import('../../../../vue_shared/components/code_dropdown/clone_code_dropdown.vue'),
  markdown__field_view: () => import('../../../../vue_shared/components/markdown/field_view.vue'),
  components__snippet_description_view: () =>
    import('../../../../snippets/components/snippet_description_view.vue'),
  components__snippet_description: () =>
    import('../../../../snippets/components/snippet_description.vue'),
  components__file_icon: () => import('../../../../vue_shared/components/file_icon.vue'),
  components__clipboard_button: () =>
    import('../../../../vue_shared/components/clipboard_button.vue'),
  components__blob_header_filepath: () =>
    import('../../../../blob/components/blob_header_filepath.vue'),
  components__blob_header_viewer_switcher: () =>
    import('../../../../blob/components/blob_header_viewer_switcher.vue'),
  components__blob_header_default_actions: () =>
    import('../../../../blob/components/blob_header_default_actions.vue'),
  components__blob_header: () => import('../../../../blob/components/blob_header.vue'),
  components__blob_content: () => import('../../../../blob/components/blob_content.vue'),
  components__snippet_blob_view: () =>
    import('../../../../snippets/components/snippet_blob_view.vue'),
  blob_viewers__simple_viewer: () =>
    import('../../../../vue_shared/components/blob_viewers/simple_viewer.vue'),
  components__global_search_hover_overlay: () =>
    import(
      '../../../../super_sidebar/components/global_search/components/global_search_hover_overlay.vue'
    ),
  components__frequent_items: () =>
    import('../../../../super_sidebar/components/global_search/components/frequent_items.vue'),
  command_palette__command_overview_dropdown: () =>
    import(
      '../../../../super_sidebar/components/global_search/command_palette/command_overview_dropdown.vue'
    ),
  components__pinned_section: () =>
    import('../../../../super_sidebar/components/pinned_section.vue'),
  components__sidebar_menu: () => import('../../../../super_sidebar/components/sidebar_menu.vue'),
  components__custom_notifications_modal: () =>
    import('../../../../notifications/components/custom_notifications_modal.vue'),
  download_dropdown__download_dropdown: () =>
    import('../../../../vue_shared/components/download_dropdown/download_dropdown.vue'),
  web_ide__confirm_fork_modal: () =>
    import('../../../../vue_shared/components/web_ide/confirm_fork_modal.vue'),
  components__web_ide_link: () =>
    import('../../../../../../../ee/app/assets/javascripts/vue_shared/components/web_ide_link.vue'),
  code_dropdown__code_dropdown: () =>
    import('../../../../vue_shared/components/code_dropdown/code_dropdown.vue'),
  components__last_commit: () => import('../../../../repository/components/last_commit.vue'),
  header_area__blob_controls: () =>
    import('../../../../repository/components/header_area/blob_controls.vue'),
  components__ref_selector: () => import('../../../../ref/components/ref_selector.vue'),
  header_area__breadcrumbs: () =>
    import('../../../../repository/components/header_area/breadcrumbs.vue'),
  table__index: () => import('../../../../repository/components/table/index.vue'),
  components__tree_content: () => import('../../../../repository/components/tree_content.vue'),
  pages__tree: () => import('../../../../repository/pages/tree.vue'),
  pages__index: () => import('../../../../repository/pages/index.vue'),
  code_owners__code_owners: () =>
    import(
      '../../../../../../../ee/app/assets/javascripts/vue_shared/components/code_owners/code_owners.vue'
    ),
  components__upload_blob_modal: () =>
    import('../../../../repository/components/upload_blob_modal.vue'),
  components__new_directory_modal: () =>
    import('../../../../repository/components/new_directory_modal.vue'),
  table__row: () => import('../../../../repository/components/table/row.vue'),
  user_avatar__user_avatar_image: () =>
    import('../../../../vue_shared/components/user_avatar/user_avatar_image.vue'),
  user_avatar__user_avatar_link: () =>
    import('../../../../vue_shared/components/user_avatar/user_avatar_link.vue'),
  components__commit_info: () => import('../../../../repository/components/commit_info.vue'),
  components__collapsible_commit_info: () =>
    import('../../../../repository/components/collapsible_commit_info.vue'),
  badges__protected_badge: () =>
    import('../../../../vue_shared/components/badges/protected_badge.vue'),
  components__flyout_menu: () => import('../../../../super_sidebar/components/flyout_menu.vue'),
  components__page_heading: () => import('../../../../vue_shared/components/page_heading.vue'),
  components__url_sync: () => import('../../../../vue_shared/components/url_sync.vue'),
  components__daterange: () => import('../../../../analytics/shared/components/daterange.vue'),
  components__throughput_stats: () =>
    import(
      '../../../../../../../ee/app/assets/javascripts/analytics/merge_request_analytics/components/throughput_stats.vue'
    ),
  components__throughput_chart: () =>
    import(
      '../../../../../../../ee/app/assets/javascripts/analytics/merge_request_analytics/components/throughput_chart.vue'
    ),
  components__throughput_table: () =>
    import(
      '../../../../../../../ee/app/assets/javascripts/analytics/merge_request_analytics/components/throughput_table.vue'
    ),
  settings__settings_block: () =>
    import('../../../../vue_shared/components/settings/settings_block.vue'),
  components__project_dropdown: () =>
    import('../../../../error_tracking_settings/components/project_dropdown.vue'),
  components__alerts_integrations_list: () =>
    import('../../../../alerts_settings/components/alerts_integrations_list.vue'),
  components__crud_component: () => import('../../../../vue_shared/components/crud_component.vue'),
  components__alerts_settings_wrapper: () =>
    import('../../../../alerts_settings/components/alerts_settings_wrapper.vue'),
  components__alert_settings_form_help_block: () =>
    import('../../../../alerts_settings/components/alert_settings_form_help_block.vue'),
  components__alert_status: () =>
    import('../../../../vue_shared/alert_details/components/alert_status.vue'),
  components__alert_mapping_builder: () =>
    import('../../../../alerts_settings/components/alert_mapping_builder.vue'),
  tooltip_on_truncate__tooltip_on_truncate: () =>
    import('../../../../vue_shared/components/tooltip_on_truncate/tooltip_on_truncate.vue'),
  severity__severity: () => import('../../../../sidebar/components/severity/severity.vue'),
  components__published_cell: () =>
    import(
      '../../../../../../../ee/app/assets/javascripts/incidents/components/published_cell.vue'
    ),
  components__boards_selector: () =>
    import('../../../../../../../ee/app/assets/javascripts/boards/components/boards_selector.vue'),
  components__board_filtered_search: () =>
    import('../../../../boards/components/board_filtered_search.vue'),
  components__local_storage_sync: () =>
    import('../../../../vue_shared/components/local_storage_sync.vue'),
  components__board_options: () => import('../../../../boards/components/board_options.vue'),
  components__issue_board_filtered_search: () =>
    import(
      '../../../../../../../ee/app/assets/javascripts/boards/components/issue_board_filtered_search.vue'
    ),
  components__board_content: () => import('../../../../boards/components/board_content.vue'),
  components__board_top_bar: () => import('../../../../boards/components/board_top_bar.vue'),
  components__board_add_new_column_trigger: () =>
    import('../../../../boards/components/board_add_new_column_trigger.vue'),
  components__toggle_epics_swimlanes: () =>
    import(
      '../../../../../../../ee/app/assets/javascripts/boards/components/toggle_epics_swimlanes.vue'
    ),
  components__board_list_header: () =>
    import(
      '../../../../../../../ee/app/assets/javascripts/boards/components/board_list_header.vue'
    ),
  components__board_list: () => import('../../../../boards/components/board_list.vue'),
  components__board_column: () => import('../../../../boards/components/board_column.vue'),
  components__item_count: () => import('../../../../boards/components/item_count.vue'),
  components__board_content_sidebar: () =>
    import('../../../../boards/components/board_content_sidebar.vue'),
  preview__index: () => import('../../../../repository/components/preview/index.vue'),
  job_details__job_app: () => import('../../../../ci/job_details/job_app.vue'),
  ci_icon__ci_icon: () => import('../../../../vue_shared/components/ci_icon/ci_icon.vue'),
  components__job_header: () => import('../../../../ci/job_details/components/job_header.vue'),
  components__stuck_block: () => import('../../../../ci/job_details/components/stuck_block.vue'),
  components__empty_state: () => import('../../../../ci/job_details/components/empty_state.vue'),
  sidebar__sidebar_header: () =>
    import('../../../../ci/job_details/components/sidebar/sidebar_header.vue'),
  sidebar__sidebar_detail_row: () =>
    import('../../../../ci/job_details/components/sidebar/sidebar_detail_row.vue'),
  sidebar__commit_block: () =>
    import('../../../../ci/job_details/components/sidebar/commit_block.vue'),
  sidebar__stages_dropdown: () =>
    import('../../../../ci/job_details/components/sidebar/stages_dropdown.vue'),
  sidebar__sidebar: () => import('../../../../ci/job_details/components/sidebar/sidebar.vue'),
  sidebar__job_container_item: () =>
    import('../../../../ci/job_details/components/sidebar/job_container_item.vue'),
  sidebar__jobs_container: () =>
    import('../../../../ci/job_details/components/sidebar/jobs_container.vue'),
  components__sidebar_peek_behavior: () =>
    import('../../../../super_sidebar/components/sidebar_peek_behavior.vue'),
  components__sidebar_hover_peek_behavior: () =>
    import('../../../../super_sidebar/components/sidebar_hover_peek_behavior.vue'),
  components__diff_stats_dropdown: () =>
    import('../../../../vue_shared/components/diff_stats_dropdown.vue'),
  components__refs_list: () =>
    import('../../../../projects/commit_box/info/components/refs_list.vue'),
  components__commit_options_dropdown: () =>
    import('../../../../projects/commit/components/commit_options_dropdown.vue'),
  components__form_modal: () => import('../../../../projects/commit/components/form_modal.vue'),
  components__diff_stats: () => import('../../../../diffs/components/diff_stats.vue'),
  components__csv_export_modal: () =>
    import('../../../../issuable/components/csv_export_modal.vue'),
  components__sidebar_dropdown: () => import('../../../../sidebar/components/sidebar_dropdown.vue'),
  milestone__milestone_dropdown: () =>
    import('../../../../sidebar/components/milestone/milestone_dropdown.vue'),
  user_select__user_select: () =>
    import('../../../../vue_shared/components/user_select/user_select.vue'),
  components__recent_searches_dropdown_content: () =>
    import('../../../../filtered_search/components/recent_searches_dropdown_content.vue'),
  components__csv_import_export_buttons: () =>
    import('../../../../issuable/components/csv_import_export_buttons.vue'),
  assignees__sidebar_participant: () =>
    import('../../../../sidebar/components/assignees/sidebar_participant.vue'),
  components__request_selector: () =>
    import('../../../../performance_bar/components/request_selector.vue'),
  components__delete_merged_branches: () =>
    import('../../../../branches/components/delete_merged_branches.vue'),
  components__branch_more_actions: () =>
    import('../../../../branches/components/branch_more_actions.vue'),
  components__graph_bar: () => import('../../../../branches/components/graph_bar.vue'),
  components__divergence_graph: () =>
    import('../../../../branches/components/divergence_graph.vue'),
  components__confirm_modal: () => import('../../../../vue_shared/components/confirm_modal.vue'),
  components__navigation_tabs: () =>
    import('../../../../vue_shared/components/navigation_tabs.vue'),
  components__keys_panel: () => import('../../../../deploy_keys/components/keys_panel.vue'),
  components__access_dropdown: () =>
    import('../../../../projects/settings/components/access_dropdown.vue'),
  components__default_branch_selector: () =>
    import('../../../../projects/settings/components/default_branch_selector.vue'),
  components__branch_rule_modal: () =>
    import('../../../../projects/settings/components/branch_rule_modal.vue'),
  components__ci_cd_catalog_wrapper: () =>
    import('../../../../releases/components/ci_cd_catalog_wrapper.vue'),
  components__releases_sort: () => import('../../../../releases/components/releases_sort.vue'),
  components__milestone_combobox: () =>
    import('../../../../milestones/components/milestone_combobox.vue'),
  markdown__toolbar_button: () =>
    import('../../../../vue_shared/components/markdown/toolbar_button.vue'),
  markdown__header: () => import('../../../../vue_shared/components/markdown/header.vue'),
  markdown__editor_mode_switcher: () =>
    import('../../../../vue_shared/components/markdown/editor_mode_switcher.vue'),
  markdown__toolbar: () => import('../../../../vue_shared/components/markdown/toolbar.vue'),
  markdown__field: () => import('../../../../vue_shared/components/markdown/field.vue'),
  markdown__markdown_editor: () =>
    import('../../../../vue_shared/components/markdown/markdown_editor.vue'),
  registry__title_area: () => import('../../../../vue_shared/components/registry/title_area.vue'),
  list__packages_list: () =>
    import(
      '../../../../packages_and_registries/package_registry/components/list/packages_list.vue'
    ),
  functional__delete_packages: () =>
    import(
      '../../../../packages_and_registries/package_registry/components/functional/delete_packages.vue'
    ),
  list__package_title: () =>
    import(
      '../../../../packages_and_registries/package_registry/components/list/package_title.vue'
    ),
  components__persisted_search: () =>
    import('../../../../packages_and_registries/shared/components/persisted_search.vue'),
  components__persisted_pagination: () =>
    import('../../../../packages_and_registries/shared/components/persisted_pagination.vue'),
  registry__registry_search: () =>
    import('../../../../vue_shared/components/registry/registry_search.vue'),
  settings__settings_section: () =>
    import('../../../../vue_shared/components/settings/settings_section.vue'),
  components__expiration_dropdown: () =>
    import(
      '../../../../packages_and_registries/settings/project/components/expiration_dropdown.vue'
    ),
  components__packages_cleanup_policy_form: () =>
    import(
      '../../../../packages_and_registries/settings/project/components/packages_cleanup_policy_form.vue'
    ),
  confirm_danger__confirm_danger_modal: () =>
    import('../../../../vue_shared/components/confirm_danger/confirm_danger_modal.vue'),
  confirm_danger__confirm_danger: () =>
    import('../../../../vue_shared/components/confirm_danger/confirm_danger.vue'),
  components__delete_label_modal: () =>
    import('../../../../labels/components/delete_label_modal.vue'),
  components__dom_element_listener: () =>
    import('../../../../vue_shared/components/dom_element_listener.vue'),
  components__geo_sites_empty_state: () =>
    import(
      '../../../../../../../ee/app/assets/javascripts/geo_sites/components/geo_sites_empty_state.vue'
    ),
  components__abuse_category: () =>
    import('../../../../admin/abuse_reports/components/abuse_category.vue'),
  registry__list_item: () => import('../../../../vue_shared/components/registry/list_item.vue'),
  components__abuse_report_row: () =>
    import('../../../../admin/abuse_reports/components/abuse_report_row.vue'),
  components__subscription_details_card: () =>
    import(
      '../../../../../../../ee/app/assets/javascripts/admin/subscriptions/show/components/subscription_details_card.vue'
    ),
  components__subscription_breakdown: () =>
    import(
      '../../../../../../../ee/app/assets/javascripts/admin/subscriptions/show/components/subscription_breakdown.vue'
    ),
  components__issuable_bulk_edit_sidebar: () =>
    import('../../../../vue_shared/issuable/list/components/issuable_bulk_edit_sidebar.vue'),
  components__empty_result: () => import('../../../../vue_shared/components/empty_result.vue'),
  labels_select_widget__dropdown_contents_labels_view: () =>
    import(
      '../../../../sidebar/components/labels/labels_select_widget/dropdown_contents_labels_view.vue'
    ),
  labels_select_widget__dropdown_footer: () =>
    import('../../../../sidebar/components/labels/labels_select_widget/dropdown_footer.vue'),
  labels_select_widget__dropdown_contents: () =>
    import('../../../../sidebar/components/labels/labels_select_widget/dropdown_contents.vue'),
  labels_select_widget__dropdown_header: () =>
    import('../../../../sidebar/components/labels/labels_select_widget/dropdown_header.vue'),
  labels_select_widget__labels_select_root: () =>
    import('../../../../sidebar/components/labels/labels_select_widget/labels_select_root.vue'),
  labels_select_widget__embedded_labels_list: () =>
    import('../../../../sidebar/components/labels/labels_select_widget/embedded_labels_list.vue'),
  components__action_card: () => import('../../../../vue_shared/components/action_card.vue'),
  components__welcome: () => import('../../../../vue_shared/new_namespace/components/welcome.vue'),
  avatars__user_avatar: () => import('../../../../members/components/avatars/user_avatar.vue'),
  table__member_avatar: () => import('../../../../members/components/table/member_avatar.vue'),
  table__members_table_cell: () =>
    import(
      '../../../../../../../ee/app/assets/javascripts/members/components/table/members_table_cell.vue'
    ),
  table__expiration_datepicker: () =>
    import('../../../../members/components/table/expiration_datepicker.vue'),
  table__member_source: () => import('../../../../members/components/table/member_source.vue'),
  table__max_role: () => import('../../../../members/components/table/max_role.vue'),
  components__user_date: () => import('../../../../vue_shared/components/user_date.vue'),
  modals__leave_modal: () => import('../../../../members/components/modals/leave_modal.vue'),
  action_dropdowns__leave_dropdown_item: () =>
    import('../../../../members/components/action_dropdowns/leave_dropdown_item.vue'),
  action_dropdowns__user_action_dropdown: () =>
    import('../../../../members/components/action_dropdowns/user_action_dropdown.vue'),
  table__member_actions: () => import('../../../../members/components/table/member_actions.vue'),
  table__member_activity: () => import('../../../../members/components/table/member_activity.vue'),
  table__members_pagination: () =>
    import('../../../../members/components/table/members_pagination.vue'),
  table__members_table: () => import('../../../../members/components/table/members_table.vue'),
  table__created_at: () => import('../../../../members/components/table/created_at.vue'),
  action_buttons__approve_access_request_button: () =>
    import('../../../../members/components/action_buttons/approve_access_request_button.vue'),
  action_buttons__remove_member_button: () =>
    import('../../../../members/components/action_buttons/remove_member_button.vue'),
  action_buttons__access_request_action_buttons: () =>
    import('../../../../members/components/action_buttons/access_request_action_buttons.vue'),
  components__invite_groups_modal: () =>
    import('../../../../invite_members/components/invite_groups_modal.vue'),
  components__invite_group_trigger: () =>
    import('../../../../invite_members/components/invite_group_trigger.vue'),
  action_dropdowns__remove_member_dropdown_item: () =>
    import('../../../../members/components/action_dropdowns/remove_member_dropdown_item.vue'),
  components__wiki_sidebar_entries: () =>
    import('../../../shared/wikis/components/wiki_sidebar_entries.vue'),
  components__clone_wiki_modal: () =>
    import('../../../shared/wikis/components/clone_wiki_modal.vue'),
  components__delete_wiki_modal: () =>
    import('../../../shared/wikis/components/delete_wiki_modal.vue'),
  components__panel_resizer: () => import('../../../../vue_shared/components/panel_resizer.vue'),
  components__wiki_sidebar_entry: () =>
    import('../../../shared/wikis/components/wiki_sidebar_entry.vue'),
  markdown__drawio_toolbar_button: () =>
    import('../../../../vue_shared/components/markdown/drawio_toolbar_button.vue'),
  components__table_of_contents_heading: () =>
    import('../../../shared/wikis/components/table_of_contents_heading.vue'),
  components__table_of_contents: () =>
    import('../../../shared/wikis/components/table_of_contents.vue'),
  set_status_modal__set_status_form: () =>
    import('../../../../set_status_modal/set_status_form.vue'),
  timezone_dropdown__timezone_dropdown: () =>
    import('../../../../vue_shared/components/timezone_dropdown/timezone_dropdown.vue'),
  components__picker: () => import('../../../../emoji/components/picker.vue'),
  components__update_username: () =>
    import('../../../../profile/account/components/update_username.vue'),
  components__delete_account_modal: () =>
    import('../../../../profile/account/components/delete_account_modal.vue'),
  components__compare_dropdown: () =>
    import('../../../../merge_requests/components/compare_dropdown.vue'),
  components__compare_app: () => import('../../../../merge_requests/components/compare_app.vue'),
  components__recovery_codes: () =>
    import('../../../../authentication/two_factor_auth/components/recovery_codes.vue'),
  components__import_project_members_modal: () =>
    import('../../../../invite_members/components/import_project_members_modal.vue'),
  components__import_project_members_trigger: () =>
    import('../../../../invite_members/components/import_project_members_trigger.vue'),
  components__members_token_select: () =>
    import('../../../../invite_members/components/members_token_select.vue'),
  components__role_selector: () => import('../../../../members/components/role_selector.vue'),
  components__content_transition: () =>
    import('../../../../invite_members/components/content_transition.vue'),
  components__active_trial_notification: () =>
    import(
      '../../../../../../../ee/app/assets/javascripts/invite_members/components/active_trial_notification.vue'
    ),
  components__gitlab_version_check_badge: () =>
    import('../../../../gitlab_version_check/components/gitlab_version_check_badge.vue'),
};

export default {
  provide() {
    return this.mockProvide;
  },
  props: {
    filePath: {
      type: String,
      required: true,
    },
    mockProps: {
      type: Object,
      required: true,
    },
    mockProvide: {
      type: Object,
      required: false,
      default: () => ({}),
    },
  },

  data() {
    return {
      component: null,
    };
  },

  async created() {
    try {
      const componentName = this.getComponentNameFromFilePath(this.filePath);
      if (componentMapping[componentName]) {
        const componentModule = await componentMapping[componentName]();
        this.component = componentModule.default || componentModule;
      } else {
        this.$emit('error', s__('Debug|Component not found.'));
      }
    } catch (error) {
      this.$emit('error', `${s__('Debug|Failed to load component:')} ${this.filePath}`);
    }
  },

  methods: {
    getComponentNameFromFilePath(filePath) {
      const parts = filePath.split('/');
      const parentFolder = parts[parts.length - 2];
      const fileName = parts[parts.length - 1].replace('.vue', ''); // Remove .vue extension

      return `${parentFolder}__${fileName}`;
    },
  },
};
</script>

<template>
  <component :is="component" v-if="component" v-bind="mockProps" />
</template>
