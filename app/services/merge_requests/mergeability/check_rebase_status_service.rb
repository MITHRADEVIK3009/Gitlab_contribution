# frozen_string_literal: true

module MergeRequests
  module Mergeability
    class CheckRebaseStatusService < CheckBaseService
      identifier :need_rebase
      description 'Checks whether the merge request needs to be rebased'

      def execute
        merge_method_overwritten =
          ProtectedBranch.merge_method_defined?(merge_request.project, merge_request.target_branch)

        ff_merge_must_be_possible =
          if merge_method_overwritten
            ProtectedBranch.ff_merge_must_be_possible?(merge_request.project,
              merge_request.target_branch)
          else
            merge_request.project.ff_merge_must_be_possible?
          end

        return inactive unless ff_merge_must_be_possible

        return inactive if Feature.enabled?(:rebase_on_merge_automatic, merge_request.project)

        if merge_request.should_be_rebased?
          failure
        else
          success
        end
      end

      def skip?
        params[:skip_rebase_check].present?
      end

      def cacheable?
        false
      end
    end
  end
end
