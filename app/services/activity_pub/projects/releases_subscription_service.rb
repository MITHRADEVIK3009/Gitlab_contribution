# frozen_string_literal: true

module ActivityPub
  module Projects
    class ReleasesSubscriptionService
      attr_reader :project, :payload, :errors, :subscription

      def initialize(project, payload)
        @project = project
        @payload = payload
        @errors = []
      end

      def follow
        unless subscriber_url
          errors << "You need to provide an actor id for your subscriber"
          return false
        end

        return true if previous_subscription.present?

        @subscription = ReleasesSubscription.new(
          subscriber_url: subscriber_url,
          subscriber_inbox_url: subscriber_inbox_url,
          payload: payload,
          project: project
        )

        unless subscription.save
          errors.concat(subscription.errors.full_messages)
          return false
        end

        enqueue_subscription
        true
      end

      def unfollow
        unless subscriber_url
          errors << "You need to provide an actor id for your unsubscribe activity"
          return false
        end

        return true unless previous_subscription.present?

        previous_subscription.destroy
      end

      private

      def subscriber_url
        return false unless payload['actor']
        return payload['actor'] if payload['actor'].is_a?(String)
        return unless payload['actor'].is_a?(Hash) && payload['actor']['id'].is_a?(String)

        payload['actor']['id']
      end

      def subscriber_inbox_url
        return unless payload['actor'].is_a?(Hash)

        payload['actor']['inbox']
      end

      def previous_subscription
        @previous_subscription ||= ReleasesSubscription.find_by_subscriber_url(subscriber_url)
      end

      def enqueue_subscription
        ReleasesSubscriptionWorker.perform_async(subscription.id)
      end
    end
  end
end
