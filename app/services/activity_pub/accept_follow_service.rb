# frozen_string_literal: true

module ActivityPub
  class AcceptFollowService
    include ActivityPubRequest

    MissingInboxURLError = Class.new(StandardError)

    attr_reader :subscription, :actor

    def initialize(subscription, actor)
      @subscription = subscription
      @actor = actor
    end

    def execute
      return if subscription.accepted?
      raise MissingInboxURLError unless subscription.subscriber_inbox_url.present?

      upload_activity(payload, subscription.subscriber_inbox_url)
      subscription.accepted!
    end

    private

    def payload
      follow = subscription.payload.dup
      follow.delete('@context')

      {
        '@context': 'https://www.w3.org/ns/activitystreams',
        id: "#{actor}#follow/#{subscription.id}/accept",
        type: 'Accept',
        actor: actor,
        object: follow
      }
    end
  end
end
