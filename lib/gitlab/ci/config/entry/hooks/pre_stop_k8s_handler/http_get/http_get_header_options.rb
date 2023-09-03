# frozen_string_literal: true

module Gitlab
  module Ci
    class Config
      module Entry
        class Hooks
          class PreStopK8sHandler
            class HttpGet
              class HttpGetHeaderOptions < ::Gitlab::Config::Entry::ComposableArray
                include ::Gitlab::Config::Entry::Validatable

                validations do
                  validates :config, type: Array
                end

                def composable_class
                  Entry::Hooks::PreStopK8sHandler::HttpGet::HttpGetHeaderOption
                end
              end
            end
          end
        end
      end
    end
  end
end
