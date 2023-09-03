# frozen_string_literal: true

module Gitlab
  module Ci
    class Config
      module Entry
        class Hooks < ::Gitlab::Config::Entry::Node
          # `Configurable` already adds `Validatable`
          include ::Gitlab::Config::Entry::Configurable

          # TODO: Inheriting should be changed because a `job:hooks` overrides all
          #       `default:hooks` now. We should implement merging; each hook must be overridden individually.
          ALLOWED_HOOKS = %i[pre_get_sources_script pre_stop_k8s_container_handler].freeze

          validations do
            validates :config, type: Hash, allowed_keys: ALLOWED_HOOKS
          end

          entry :pre_get_sources_script, Entry::Commands,
            description: 'Commands that will be executed on Runner before cloning/fetching the Git repository.'

          entry :pre_stop_k8s_container_handler, Entry::Hooks::PreStopK8sHandler,
            description: 'Handler that will be executed on a K8S Runner before stopping the build container.'

          def value
            super.merge(
              pre_get_sources_script: pre_get_sources_script_value,
              pre_stop_k8s_container_handler:
                hooks_pre_stop_k8s_container_handler_enabled? ? pre_stop_k8s_container_handler_value : nil
            ).compact
          end

          def hooks_pre_stop_k8s_container_handler_enabled?
            YamlProcessor::FeatureFlags.enabled?(:ci_hooks_pre_stop_k8s_container_handler)
          end
        end
      end
    end
  end
end
