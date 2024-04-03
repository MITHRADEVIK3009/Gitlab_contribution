# frozen_string_literal: true

module Ci
  module StuckBuilds
    class DropPreparingService
      include DropHelpers
      # TODO (john.parent): reconsider the timeout below
      BUILD_PREPARING_OUTDATED_TIMEOUT = 1.day
      BUILD_PREPARING_STUCK_TIMEOUT = 1.hour

      def execute
        Gitlab::AppLogger.info "#{self.class}: Cleaning preparing timed-out builds"

        drop(
          preparing_builds(BUILD_PREPRARING_OUTDATED_TIMEOUT.ago),
          failure_reason: :stuck_or_timeout_failure
        )

        drop_stuck(
          preparing_builds(BUILD_PREPRARING_STUCK_TIMEOUT.ago),
          failure_reason: :stuck_or_timeout_failure
        )
      end

      private

      # rubocop: disable CodeReuse/ActiveRecord -- Does not need to be part of model
      # We're adding the ordering clause by `created_at` and `project_id`
      # because we want to force the query planner to use the
      # `ci_builds_gitlab_monitor_metrics` index all the time.
      def preparing_builds(timeout)
        Ci::Build
          .preparing
          .created_at_before(timeout)
          .updated_at_before(timeout)
          .order(created_at: :asc, project_id: :asc)
      end
      # rubocop: enable CodeReuse/ActiveRecord
    end
  end
end
