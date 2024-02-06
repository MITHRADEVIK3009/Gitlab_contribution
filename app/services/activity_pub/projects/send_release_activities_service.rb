# frozen_string_literal: true

module ActivityPub
  module Projects
    class SendReleaseActivitiesService
      include ActivityPubRequest

      MAX_REQUEST_PER_RUN = 100

      attr_reader :release, :activity

      def initialize(release, activity)
        @release = release
        @activity = activity
        @has_more = true
      end

      def execute
        subscriptions = ReleasesSubscription.pending_notification(release)

        shared_inboxes = subscriptions.with_shared_inbox.group_by_shared_inbox.with_limit(MAX_REQUEST_PER_RUN)

        if shared_inboxes.count.present?
          notify_shared_inboxes(shared_inboxes)
          return
        end
          
        individual_inboxes = subscriptions.without_shared_inbox.with_limit(MAX_REQUEST_PER_RUN)

        if individual_inboxes.empty?
          @has_more = false
          return
        end

        notify_individuals(individual_inboxes)
      end

      def has_more?
        @has_more
      end

      private

      def notify_shared_inboxes(subscriptions)
        subscriptions.each do |subscription|
          begin
            upload_activity(activity, subscription.shared_inbox_url)
          rescue ActivityPub::ThirdPartyError
          end

          ReleasesSubscription.touch_shared_inbox(release.project_id, subscription.shared_inbox_url)
        end
      end

      def notify_individuals(subscriptions)
        subscriptions.each do |subscription|
          begin
            upload_activity(activity, subscription.subscriber_inbox_url)
          rescue ActivityPub::ThirdPartyError
          end

          subscription.touch
        end
      end
    end
  end
end
