# frozen_string_literal: true

module Gitlab
  module Faraday
    # Simple Faraday Middleware that logs any Client Error in Faraday Requests
    # (https://lostisland.github.io/faraday/middleware/)
    # Currently enabled by the feature :log_client_error_middleware
    class ClientErrorLogger < ::Faraday::Middleware
      def call(env)
        @app.call(env).on_complete do |response_env|
          client_error_status = (400...500)
          case response_env[:status]
          when client_error_status
            Gitlab::ErrorTracking.log_exception(
              ClientRequestException.new(env.url,
                response_env.status, response_env.body
              )
            )
          end
        end
      end
    end

    class ClientRequestException < StandardError
      attr_reader :url, :status, :body

      def initialize(url, status, body)
        @status = status
        @url = url
        @body = body
        msg = "Request #{url} failed with status code #{status} with response body: #{body}"
        super(msg)
      end
    end
  end
end
