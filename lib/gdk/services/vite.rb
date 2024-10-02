# frozen_string_literal: true

module GDK
  module Services
    # Rails web frontend server
    class Vite < Base
      def name
        'vite'
      end

      def command
        %w[support/exec-cd gitlab bundle exec vite dev]
      end

      def enabled?
        config.vite.__safe_enabled?
      end

      def env
        e = {
          GITLAB_UI_WATCH: config.gitlab_ui?,
          VITE_RUBY_PORT: config.vite.port
        }

        e[:VUE_VERSION] = config.vite.vue_version if config.vite.__set_vue_version

        e
      end
    end
  end
end
