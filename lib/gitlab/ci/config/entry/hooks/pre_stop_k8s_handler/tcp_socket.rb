# frozen_string_literal: true

module Gitlab
  module Ci
    class Config
      module Entry
        class Hooks
          class PreStopK8sHandler
            class TcpSocket < ::Gitlab::Config::Entry::Node
              include ::Gitlab::Config::Entry::Attributable
              include ::Gitlab::Config::Entry::Validatable

              ALLOWED_TCP_SOCKET_OPTIONS = %i[port host].freeze
              attributes ALLOWED_TCP_SOCKET_OPTIONS

              validations do
                validates :config, type: Hash, allowed_keys: ALLOWED_TCP_SOCKET_OPTIONS
                validates :config, presence: true
                validates :config, length: { maximum: 2 }
                # Only required key
                validates :port, presence: true,
                  numericality: { only_integer: true, greater_than_or_equal_to: 0, less_than_or_equal_to: 65535 }
                validates :host, type: String, allow_nil: true
              end
            end
          end
        end
      end
    end
  end
end
