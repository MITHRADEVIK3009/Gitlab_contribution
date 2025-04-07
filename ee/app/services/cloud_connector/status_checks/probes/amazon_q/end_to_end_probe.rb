# frozen_string_literal: true

module CloudConnector
  module StatusChecks
    module Probes
      module AmazonQ
        # Performs a real request using the current user to verify that AI features work.
        class EndToEndProbe < BaseProbe
          extend ::Gitlab::Utils::Override

          MESSAGE_PREFIX = "Authentication with Amazon Q"
          STATUS_MESSAGES = {
            "GITLAB_INSTANCE_REACHABILITY" => "Checking if GitLab instance is reachable by Amazon Q",
            "GITLAB_CREDENTIAL_VALIDITY" => "Checking if GitLab credentials are valid"
          }.freeze

          validate :check_user_exists

          def initialize(user)
            @user = user
          end

          def execute
            return failure(failure_message) unless valid?

            verify_oauth_app_probe_results
          end

          private

          attr_reader :user

          def check_user_exists
            errors.add(:base, 'User not provided') unless user
          end

          def verify_oauth_app_probe_results
            return unless user

            response = ::Gitlab::Llm::QAi::Client.new(user).test_auth_app_connection
            details = response.parsed_response['detail']

            return [create_result(false, "#{MESSAGE_PREFIX}: #{details || 'Unknown Error'}")] unless response.success?

            details.filter_map do |check_code, results|
              message = STATUS_MESSAGES[check_code]
              next if message.blank?

              case results['status']
              when 'PASSED'
                create_result(true, message)
              when 'FAILED'
                create_result(false, "#{message}: #{results['message']}")
              end
            end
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
