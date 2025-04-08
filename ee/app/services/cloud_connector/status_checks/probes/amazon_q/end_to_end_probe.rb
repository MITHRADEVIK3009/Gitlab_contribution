# frozen_string_literal: true

module CloudConnector
  module StatusChecks
    module Probes
      module AmazonQ
        # Performs a connectivity check request to Amazon Q to verify that
        # GitLab can perform requests to Amazon Q and Amazon Q can perform API requests
        # back to the GitLab instance.
        class EndToEndProbe < BaseProbe
          extend ::Gitlab::Utils::Override

          CONNECTIVITY_CHECK_FAILED = "Amazon Q connectivity check failed"
          CONNECTIVITY_CHECK_FAILED_UNKNOWN_ERROR = "Unknown error"
          STATUS_CODE_PASSED = "PASSED"
          STATUS_CODE_FAILED = "FAILED"
          STATUS_MESSAGES = {
            "GITLAB_INSTANCE_REACHABILITY" => "GitLab instance is reachable by Amazon Q",
            "GITLAB_CREDENTIAL_VALIDITY" => "GitLab credentials used by Amazon Q are valid"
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

            response = ::Gitlab::Llm::QAi::Client.new(user).test_connection
            body = response.parsed_response

            unless response.success?
              message = body&.dig('detail') || CONNECTIVITY_CHECK_FAILED_UNKNOWN_ERROR
              return [create_result(false, "#{CONNECTIVITY_CHECK_FAILED}: #{message}")]
            end

            body.filter_map do |check_code, results|
              message = STATUS_MESSAGES[check_code]
              next if message.blank?

              case results['status']
              when STATUS_CODE_PASSED
                create_result(true, message)
              when STATUS_CODE_FAILED
                create_result(false, "Checking if #{message} failed: #{results['message']}")
              end
            end
          end
        end
      end
    end
  end
end
