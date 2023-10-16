# frozen_string_literal: true

module EE
  module Gitlab
    module ContributionsCalendar
      extend ::Gitlab::Utils::Override

      def initialize(contributor, current_user = nil)
        super

        @groups =
          ::Users::ContributedGroupsFinder.new(contributor)
            .execute(current_user, ignore_visibility: @contributor.include_private_contributions?)
      end

      private

      override :ee_events_created_between
      def ee_events_created_between(start_time, end_time)
        group_events = group_events_created_between(start_time, end_time, feature: :epics)
        return [] if group_events.none?

        epic_events = group_events.epics.for_action(%i[created closed reopened])
        note_events = group_events.for_action(:commented)

        [epic_events, note_events]
      end

      def group_events_created_between(start_time, end_time, feature:)
        authed_groups =
          if contributor.include_private_contributions?
            contributed_group_ids
          else
            groups.filter_map { |group| group.id if group.licensed_feature_available?(feature) }
          end

        # rubocop: disable CodeReuse/ActiveRecord
        contribution_events(start_time, end_time).where(group_id: authed_groups)
        # rubocop: enable CodeReuse/ActiveRecord
      end

      def contributed_group_ids
        @contributed_group_ids ||= groups.distinct.pluck(:id) # rubocop: disable CodeReuse/ActiveRecord
      end
    end
  end
end
