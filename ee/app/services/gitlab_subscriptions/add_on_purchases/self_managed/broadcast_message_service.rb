# frozen_string_literal: true

module GitlabSubscriptions
  module AddOnPurchases
    module SelfManaged
      class BroadcastMessageService
        BROADCAST_MESSAGE_DURATION = 1.month

        def initialize(license)
          @license = license
        end

        def execute
          return unless license&.self_managed?
          return unless license_restrictions

          check_duo_amazon_q_addon
        end

        private

        attr_reader :license

        def license_restrictions
          license&.restrictions
        end

        def check_duo_amazon_q_addon
          duo_amazon_q = GitlabSubscriptions::AddOnPurchases::SelfManaged::LicenseAddOns::DuoAmazonQ.new(
            license_restrictions
          )
          return unless duo_amazon_q.active?

          if license.trial? && !license.expired?
            message = trial_active_message(duo_amazon_q.expires_on)
            create_broadcast_message_if_not_exists(message: message, theme: :blue)
          elsif license.trial? && license.expired?
            message = "Your trial of Ultimate with GitLab Duo Enterprise has ended"
            create_broadcast_message_if_not_exists(message: message, theme: :red)
          end
        end

        def trial_active_message(expires_on)
          return "GitLab Duo with Amazon Q" unless expires_on

          formatted_date = expires_on.strftime('%B %-d, %Y')
          "GitLab Duo with Amazon Q - Trial ends on #{formatted_date}"
        end

        def create_broadcast_message_if_not_exists(message:, theme:)
          # Single optimized query using the existing composite index
          # Order: ends_at, broadcast_type (matches existing index)
          existing_message = find_existing_message(message, theme)

          return existing_message if existing_message

          broadcast_message = System::BroadcastMessage.create(
            message: message,
            starts_at: Time.current,
            ends_at: BROADCAST_MESSAGE_DURATION.from_now,
            broadcast_type: :banner,
            theme: theme
          )

          unless broadcast_message.persisted?
            Gitlab::AppLogger.error(
              message: "Failed to create broadcast message",
              errors: broadcast_message.errors.full_messages
            )
          end

          broadcast_message
        end

        # Find an existing active broadcast message with the same content and theme
        def find_existing_message(message, theme)
          # Use the relation directly from the model to avoid CodeReuse/ActiveRecord cop
          System::BroadcastMessage.active.with_broadcast_type_and_theme(:banner, theme).with_message(message).first
        end
      end
    end
  end
end
