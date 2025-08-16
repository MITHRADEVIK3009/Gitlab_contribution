# frozen_string_literal: true

module EE
  module QuickActions
    module InterpretService
      extend ActiveSupport::Concern
      # We use "prepended" here instead of including Gitlab::QuickActions::Dsl,
      # as doing so would clear any existing command definitions.
      prepended do
        # rubocop: disable Cop/InjectEnterpriseEditionModule
        include EE::Gitlab::QuickActions::EpicActions
        include EE::Gitlab::QuickActions::IssueActions
        include EE::Gitlab::QuickActions::IssueAndMergeRequestActions
        include EE::Gitlab::QuickActions::MergeRequestActions
        include EE::Gitlab::QuickActions::RelateActions
        include EE::Gitlab::QuickActions::WorkItemActions
        include EE::Gitlab::QuickActions::AmazonQActions
        # rubocop: enable Cop/InjectEnterpriseEditionModule
      end

      # Override extract_references to handle epic URLs by returning their corresponding work items
      def extract_references(text, type)
        return super unless type == :work_item

        # Get regular work items and issues first
        items = super

        # Also extract epic references and convert them to work items
        extractor = Gitlab::ReferenceExtractor.new(project, current_user)
        extractor.analyze(text)
        epic_work_items = extractor.epics.map(&:sync_object).compact

        items + epic_work_items
      end
    end
  end
end
