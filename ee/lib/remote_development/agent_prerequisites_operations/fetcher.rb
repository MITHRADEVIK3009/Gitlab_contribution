# frozen_string_literal: true

module RemoteDevelopment
  module AgentPrerequisitesOperations
    class Fetcher
      include Messages

      # @param [Hash] context
      # @return [Gitlab::Fp::Result]
      def self.fetch(context)
        context => {
          agent: Clusters::Agent => agent
        }

        workspace_agent_config = WorkspacesAgentConfig.find_by(agent: agent) # rubocop:disable CodeReuse/ActiveRecord -- We don't want to use a finder, we want to use find_by because it's more concise

        workspace_namespace_mode = if workspace_agent_config.shared_namespace.empty?
                                     "unique"
                                   else
                                     "shared"
                                   end

        shared_namespace = workspace_agent_configs.shared_namespace
        context.merge(
          response_payload: {
            workspace_namespace_mode: workspace_namespace_mode,
            shared_namespace: shared_namespace
          }
        )
      end
    end
  end
end
