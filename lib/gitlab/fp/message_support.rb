# frozen_string_literal: true

require "active_model/errors"

module Gitlab
  module Fp
    module MessageSupport
      # @param [Class] base
      # @return void
      def self.extended(base)
        base.class_eval do
          private_class_method :generate_error_response_from_message
        end
      end

      # @param [Gitlab::Fp::Message] message
      # @param [Symbol] reason
      # @return [Hash]
      def generate_error_response_from_message(message:, reason:)
        details =
          case message.content
          in {}
            nil
          in { details: String => error_detail }
            error_detail
          in { details: Array => error_details }
            # NOTE: This join string intentionally has two spaces, so that it is a unique pattern which can be
            # split and parsed on the client if desired, to be presented in separate HTML elements.
            # We may eventually return an array of error messages, but this is a workaround for now.
            error_details
          in { errors: ActiveModel::Errors => errors }
            errors.full_messages.join(",  ")
          else
            raise "Unexpected message content, add a case to pattern match it and convert it to a String."
          end
        # NOTE: Safe navigation operator is used here to prevent a type error, because Module#name is a 'String | nil'
        message_string = message.class.name&.demodulize&.underscore&.humanize

        error_message = if details.is_a?(String)
                          details ? "#{message_string}: #{details}" : message_string
                        elsif details.is_a?(Array)
                          details.map do |error|
                            "#{message_string}: #{error}"
                          end
                        else
                          message_string
                        end

        { status: :error, message: error_message, reason: reason }
      end
    end
  end
end
