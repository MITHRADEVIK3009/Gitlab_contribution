# frozen_string_literal: true

module CloudConnector
  module StatusChecks
    module Probes
      module AmazonQ
        # Performs a real request using the current user to verify that AI features work.
        class EndToEndProbe < BaseProbe
          extend ::Gitlab::Utils::Override

          validate :check_user_exists
          validate :validate_auth_app

          ERROR_MESSAGES = {
            'GITLAB_INSTANCE_REACHABILITY' => -> { _('GitLab instance is unreachable from Amazon Q') },
            'GITLAB_CREDENTIAL_VALIDITY' => -> { _('GitLab instance authentication failed') },
            'DEFAULT' => -> { _('Amazon Q connectivity check failed') }
          }.freeze

          def initialize(user)
            @user = user
          end

          private

          attr_reader :user

          override :success_message
          def success_message
            _('Authentication with Amazon Q endpoint of AI Gateway succeeded.')
          end

          def check_user_exists
            errors.add(:base, 'User not provided') unless user
          end

          def validate_auth_app
            return unless user

            error_list = ::Gitlab::Llm::QAi::Client.new(user).test_auth_app_connection
            pp "amazon_q: error_list=#{error_list}"
            return if error_list.empty?

            error_list.each do |error|
              if error.is_a?(Hash)
                error.each_pair do |key, value|
                  errors.add(:base, failure_text(key, value))
                end
              else
                errors.add(:base, failure_text('DEFAULT', error))
              end
            end

            pp "amazon_q: errors=#{errors}"
            errors
          end

          def failure_text(error_key, error)
            message = ERROR_MESSAGES[error_key]&.call || ERROR_MESSAGES['DEFAULT'].call
            format('%{message}. Error: %{error}', message: message, error: error)
          end
        end
      end
    end
  end
end
