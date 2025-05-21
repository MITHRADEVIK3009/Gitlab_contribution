# frozen_string_literal: true

module Mutations
  module Ai
    class AmazonQCodeReviewFeedback < BaseMutation
      graphql_name 'AmazonQCodeReviewFeedback'

      include Routing::PseudonymizationHelper

      argument :note_id, Types::GlobalIDType[::Note], required: true, description: 'Amazon Q code review note ID.'
      argument :tracking_event, ::Types::Tracking::EventInputType, required: false, description: 'Tracking event data.'

      def resolve(**args)
        raise_resource_not_available_error! unless current_user

        note = GitlabSchema.object_from_id(args[:note_id])
        raise_resource_not_available_error! unless note

        # Track the feedback event
        track_snowplow_event(args[:tracking_event], note)

        { errors: [] }
      rescue ActiveRecord::RecordNotFound
        raise_resource_not_available_error!
      end

      private

      def track_snowplow_event(event, note)
        return unless event

        extra = event.extra.is_a?(Hash) ? event.extra.slice('extendedFeedback') : {}

        Gitlab::Tracking.event(
          event.category,
          event.action,
          user: current_user,
          label: event.label,
          property: event.property,
          note_id: note.id,
          cleanedUrl: cleaned_url,
          **extra
        )
      end

      def cleaned_url
        url = context[:request].headers["Referer"]

        # Pseudo-anonymize the URL to remove identifiable information
        url = masked_referrer_url(url)

        return unless url

        uri = URI.parse(url)
        path = uri.path

        # Remove all numbers, as they do not provide any value
        path = path.gsub(/\d+/, '')

        # Remove repetitive slashes
        path.squeeze('/')
      end
    end
  end
end
