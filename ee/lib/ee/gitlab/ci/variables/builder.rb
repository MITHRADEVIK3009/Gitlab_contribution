# frozen_string_literal: true

module EE
  module Gitlab
    module Ci
      module Variables
        module Builder
          extend ::Gitlab::Utils::Override

          override :initialize
          def initialize(pipeline)
            super

            @scan_execution_policies_variables_builder =
              ::Gitlab::Ci::Variables::Builder::ScanExecutionPolicies.new(pipeline)
          end

          override :scoped_variables
          def scoped_variables(job, environment:, dependencies:, job_attributes: {})
            super.tap do |variables|
              variables.concat(scan_execution_policies_variables_builder.variables(job))
              # Reapply the PEP job YAML variables at the end to enforce the highest precedence
              variables.concat(pipeline_execution_policy_variables(
                job.options,
                job_attributes[:yaml_variables] || job.yaml_variables
              ))
            end
          end

          private

          attr_reader :scan_execution_policies_variables_builder

          def pipeline_execution_policy_variables(options, yaml_variables)
            return [] unless !!options&.dig(:execution_policy_job)

            yaml_variables
          end
        end
      end
    end
  end
end
