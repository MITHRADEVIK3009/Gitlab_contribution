# frozen_string_literal: true

require 'pathname'

module GDK
  module Services
    class GitlabHttpRouter < Base
      def name
        'gitlab-http-router'
      end

      def command
        base_command = "support/exec-cd gitlab-http-router npx wrangler dev -e dev --ip #{config.hostname} --port #{active_port} --var"
        base_command << if config.gitlab_topology_service.enabled?
                          " GITLAB_TOPOLOGY_SERVICE_URL:http://localhost:#{config.gitlab_topology_service.rest_port}"
                        else
                          " GITLAB_PROXY_HOST:#{gitlab_host}"
                        end

        return base_command unless config.https?

        base_command << " --local-protocol https --https-key-path #{key_path} --https-cert-path #{certificate_path}"
      end

      def ready_message
        "The HTTP Router is available at #{listen_address}."
      end

      def enabled?
        config.gitlab_http_router.enabled?
      end

      def env
        return super unless config.https?

        {
          NODE_EXTRA_CA_CERTS: "$(mkcert -CAROOT)/rootCA.pem"
        }
      end

      private

      def protocol
        config.https? ? :https : :http
      end

      def listen_address
        klass = config.https? ? URI::HTTPS : URI::HTTP

        klass.build(host: config.hostname, port: active_port)
      end

      def key_path
        File.expand_path(config.nginx.ssl.key)
      end

      def certificate_path
        File.expand_path(config.nginx.ssl.certificate)
      end

      def active_port
        if config.gitlab_http_router.use_distinct_port?
          config.gitlab_http_router.port
        else
          config.port
        end
      end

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
