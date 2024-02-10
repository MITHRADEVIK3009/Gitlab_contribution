# frozen_string_literal: true

module ActivityPub
  module Projects
    class PublishReleaseActivitiesWorker
      include Gitlab::EventStore::Subscriber

      idempotent!
      worker_has_external_dependencies!
      feature_category :release_orchestration
      data_consistency :delayed
      queue_namespace :activity_pub

      def handle_event(event)
        release = Release.find_by_id(event.data[:release_id])
        return unless release

        service = SendReleaseActivitiesService.new(release, activity_for(release))
        service.execute

        return unless service.has_pending_subscriptions?

        PublishReleaseActivitiesWorker.perform_async(::Projects::ReleasePublishedEvent, event.data)
      end

      private

      def activity_for(release)
        # Not being able to use serializer here is a serious problem, given the
        # activity we send here is the exact same data generated for
        # ActivityPub::Projects::ReleasesController#outbox, and the same thing
        # will happen for all actors (they provide the same data both in their
        # `#outbox` endpoint and when sending out activities from workers).
        #
        # Disabling the rule for now, we need to discuss that.
        serializer = ActivityPub::PublishReleaseActivitySerializer.new # rubocop:disable CodeReuse/Serializer -- see above.
        serializer.represent(release)
      end
    end
  end
end
