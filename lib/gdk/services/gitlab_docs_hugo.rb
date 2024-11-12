# frozen_string_literal: true

module GDK
  module Services
    class GitlabDocsHugo < Base
      BASE_COMMAND = "support/exec-cd gitlab-docs-hugo hugo serve --cleanDestinationDir --baseURL %{protocol}://%{hostname} --port %{port} --bind %{hostname}"
      HTTPS_COMMAND = ' --tlsAuto'

      def name
        'gitlab-docs-hugo'
      end

      def command
        base_command = format(BASE_COMMAND, { protocol: protocol, hostname: config.hostname, port: config.gitlab_docs_hugo.port })

        return base_command unless config.https?

        base_command << HTTPS_COMMAND
      end

      def protocol
        config.https? ? :https : :http
      end

      def ready_message
        "GitLab Docs Hugo is available at #{protocol}://#{config.hostname}:#{config.gitlab_docs_hugo.port}."
      end

      def enabled?
        config.gitlab_docs_hugo.enabled?
      end
    end
  end
end
