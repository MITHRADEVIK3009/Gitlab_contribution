# frozen_string_literal: true

module Projects
  module BranchRules
    module MergeMethods
      class UpdateService < BaseService
        AUTHORIZATION_ERROR_MESSAGE = 'Not authorized'

        def initialize(branch_rule, merge_method:, current_user:)
          @branch_rule = branch_rule
          @merge_method = merge_method
          @current_user = current_user
        end

        def execute
          return ServiceResponse.error(message: AUTHORIZATION_ERROR_MESSAGE) unless authorized?

          if branch_rule.is_a?(::Projects::AllBranchesRule)
            execute_on_all_branches_rule
          else
            execute_on_branch_rule
          end
        end

        private

        attr_reader :branch_rule, :merge_method, :current_user

        def execute_on_all_branches_rule
          result = Projects::UpdateService.new(project, current_user,
            merge_requests_ff_only_enabled: merge_method == 2,
            merge_requests_rebase_enabled: merge_method == 2 || merge_method == 1
          ).execute

          return ServiceResponse.error(message: result[:message]) unless result[:status] == :success

          success_response
        end

        def execute_on_branch_rule
          protected_branch.merge_method.delete if protected_branch.merge_method

          protected_branch.create_merge_method(merge_method: merge_method, project: project)

          success_response
        end

        def success_response
          ServiceResponse.success(payload: branch_rule.merge_method)
        end

        def project
          branch_rule.project
        end

        def protected_branch
          branch_rule.protected_branch
        end

        def authorized?
          Ability.allowed?(current_user, :update_merge_method, branch_rule)
        end
      end
    end
  end
end

::Projects::BranchRules::MergeMethods::UpdateService.prepend_mod
