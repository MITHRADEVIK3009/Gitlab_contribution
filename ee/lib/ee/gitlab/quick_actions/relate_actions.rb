# frozen_string_literal: true

module EE
  module Gitlab
    module QuickActions
      module RelateActions
        extend ActiveSupport::Concern
        extend ::Gitlab::Utils::Override
        include ::Gitlab::QuickActions::Dsl

        included do
          desc { _('Link items blocked by this item') }
          explanation do |target_issues|
            format(_("Set this %{work_item_type} as blocking %{target}."),
              work_item_type: work_item_type(quick_action_target), target: target_issues.to_sentence)
          end
          execution_message do |target_issues|
            format(_("Added %{target} as a linked item blocked by this %{work_item_type}."),
              work_item_type: work_item_type(quick_action_target), target: target_issues.to_sentence)
          end
          params '<#item | group/project#item | item URL>'
          types Issue
          condition { can_block_issues? }
          parse_params { |issues| format_params(issues) }
          command :blocks do |target_issues|
            create_links(target_issues, type: 'blocks')
          end

          desc { _('Link items blocking this item') }
          explanation do |target_issues|
            format(_("Set this %{work_item_type} as blocked by %{target}."),
              work_item_type: work_item_type(quick_action_target), target: target_issues.to_sentence)
          end
          execution_message do |target_issues|
            format(_("Added %{target} as a linked item blocking this %{work_item_type}."),
              work_item_type: work_item_type(quick_action_target), target: target_issues.to_sentence)
          end
          params '<#item | group/project#item | item URL>'
          types Issue
          condition { can_block_issues? }
          parse_params { |issues| format_params(issues) }
          command :blocked_by do |target_issues|
            create_links(target_issues, type: 'is_blocked_by')
          end

          # Override unlink command to support epic URLs
          desc { _("Remove linked item") }
          explanation do |issue|
            format(_('Removes linked item %{issue_ref}.'), issue_ref: issue.to_reference(quick_action_target))
          end
          execution_message do |issue|
            format(_('Removed linked item %{issue_ref}.'), issue_ref: issue.to_reference(quick_action_target))
          end
          params '<#item | group/project#item | item URL>'
          types Issue
          condition { can_admin_link? }
          parse_params do |issue_param|
            items =
              extract_references(issue_param, :issue) +
              extract_references(issue_param, :work_item) +
              extract_references(issue_param, :epic)
            items.first
          end
          command :unlink do |issue|
            target_work_item = find_work_item(issue)
            source_work_item = find_work_item(quick_action_target)

            if work_item_link_exists?(source_work_item, target_work_item)
              user = current_user
              call_link_service(proc do
                ::WorkItems::RelatedWorkItemLinks::DestroyService.new(
                  source_work_item,
                  user,
                  { item_ids: [target_work_item.id] }
                ).execute
              end)
            else
              @execution_message[:unlink] = _('No linked issue matches the provided parameter.')
            end
          end
        end

        private

        def find_work_item(issue_or_epic)
          return issue_or_epic.sync_object if issue_or_epic.is_a?(Epic)

          issue_or_epic
        end

        override :extract_references
        def extract_references(text, type)
          if type == :epic
            extractor = ::Gitlab::ReferenceExtractor.new(project, current_user)
            extractor.analyze(text, author: current_user)
            extractor.epics
          else
            super
          end
        end

        def work_item_link_exists?(source, target)
          source &&
            target &&
            ::WorkItems::RelatedWorkItemLink.for_items(source, target).exists?
        end

        def can_block_issues?
          License.feature_available?(:blocked_issues) && can_admin_link?
        end

        def work_item_type(work_item)
          work_item.work_item_type.name.downcase
        end
      end
    end
  end
end
