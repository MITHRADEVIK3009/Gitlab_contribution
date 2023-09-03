# frozen_string_literal: true

module Gitlab
  module Ci
    class Config
      module Entry
        class Hooks
          class PreStopK8sHandler
            class HttpGet < ::Gitlab::Config::Entry::Node
              include ::Gitlab::Config::Entry::Attributable
              include ::Gitlab::Config::Entry::Configurable

              ALLOWED_HTTP_GET_OPTIONS = %i[port host path scheme http_headers].freeze
              attributes ALLOWED_HTTP_GET_OPTIONS

              entry :http_headers, Entry::Hooks::PreStopK8sHandler::HttpGet::HttpGetHeaderOptions,
                description: 'HTTPHeaders is used to specify the HTTP headers to be added to the request.'

              validations do
                validates :config, type: Hash, allowed_keys: ALLOWED_HTTP_GET_OPTIONS
                validates :config, presence: true
                validates :config, length: { maximum: 5 }
                # Only required key
                validates :port, presence: true,
                  numericality: { only_integer: true, greater_than_or_equal_to: 0, less_than_or_equal_to: 65535 }
                validates :host, type: String, allow_nil: true
                validates :path, type: String, allow_nil: true
                validates :scheme, type: String, allow_nil: true
              end
            end
          end
        end
      end
    end
  end
end
