# frozen_string_literal: true

module Resolvers
  class ProjectContainerRegistryProtectionRulesCountResolver < BaseResolver
    type Types::ContainerRegistry::Protection::RuleType.connection_type, null: true

    alias_method :project, :object

    def resolve(**_args)
      return 0 if Feature.disabled?(:container_registry_protected_containers, project)

      project.container_registry_protection_rules.size
    end
  end
end
