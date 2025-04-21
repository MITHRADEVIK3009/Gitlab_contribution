# frozen_string_literal: true

module GDK
  module Services
    class DuoWorkflowService < Base
      def name
        'duo-workflow-service'
      end

      def command
        if config.duo_workflow.run_service_in_ai_gateway_repo
          'support/exec-cd gitlab-ai-gateway poetry run duo-workflow-service'
        else
          'support/exec-cd duo-workflow-service poetry run duo-workflow-service'
        end
      end

      def env
        { 'PORT' => config.duo_workflow.port }
      end

      def enabled?
        config.duo_workflow?
      end
    end
  end
end
