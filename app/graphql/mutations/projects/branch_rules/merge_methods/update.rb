# frozen_string_literal: true

module Mutations
  module Projects
    module BranchRules
      module MergeMethods
        class Update < BaseMutation
          graphql_name 'BranchRuleMergeMethodUpdate'
          description 'Update a merge method for a branch rule'

          authorize :update_merge_method
          argument :branch_rule_id, ::Types::GlobalIDType[::Projects::BranchRule],
            required: true,
            description: 'Global ID of the branch rule.'

          argument :merge_method, ::Types::Projects::BranchRules::MergeMethodSettingEnum,
            required: true,
            description: 'Merge method after mutation.'

          field :merge_method,
            type: ::Types::Projects::BranchRules::MergeMethodType,
            null: true,
            description: 'Updated merge method after mutation.'

          def resolve(branch_rule_id:, merge_method:)
            branch_rule = authorized_find!(id: branch_rule_id)

            service_response = ::Projects::BranchRules::MergeMethods::UpdateService.new(
              branch_rule,
              merge_method: merge_method,
              current_user: current_user
            ).execute

            {
              merge_method: (service_response.payload if service_response.success?),
              errors: service_response.errors
            }
          end
        end
      end
    end
  end
end

Mutations::Projects::BranchRules::MergeMethods::Update.prepend_mod
