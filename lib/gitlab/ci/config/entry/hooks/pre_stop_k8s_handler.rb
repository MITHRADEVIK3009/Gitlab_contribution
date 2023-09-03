# frozen_string_literal: true

module Gitlab
  module Ci
    class Config
      module Entry
        class Hooks
          # For more context: https://docs.gitlab.com/runner/executors/kubernetes.html#configure-a-container-lifecycle-hook
          class PreStopK8sHandler < ::Gitlab::Config::Entry::Node
            include ::Gitlab::Config::Entry::Configurable

            ALLOWED_HANDLER_TYPES = %i[exec http_get tcp_socket].freeze

            entry :exec, Entry::Commands,
              description: 'Command is a type of handler that allows a script to be executed.'
            entry :http_get, Entry::Hooks::PreStopK8sHandler::HttpGet,
              description: 'HTTPGet is a handler that allows a specific http request to be sent.'
            entry :tcp_socket, Entry::Hooks::PreStopK8sHandler::TcpSocket,
              description: 'TCPSocket is a handler that allows a specific tcp request to be sent.'

            validations do
              validates :config, type: Hash, allowed_keys: ALLOWED_HANDLER_TYPES
              validates :config, presence: true
              validates :config, length: { maximum: 1 }
            end
          end
        end
      end
    end
  end
end
