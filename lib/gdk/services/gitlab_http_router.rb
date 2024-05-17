# frozen_string_literal: true

module GDK
  module Services
    class GitLabHttpRouter < Base
      def name
        'gitlab-http-router'
      end

      def command
        "support/exec-cd gitlab-http-router npx wrangler dev -e dev --port #{config.gitlab_http_router.__active_port} --var GITLAB_PROXY_HOST:#{gitlab_host}"
      end

      def enabled?
        config.gitlab_http_router.enabled?
      end

      private

      def gitlab_host
        if config.nginx?
          config.nginx.__listen_address
        else
          config.workhorse.__listen_address
        end
      end
    end
  end
end
