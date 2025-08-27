# frozen_string_literal: true

module Gitlab
  module Llm
    module MergeRequests
      class SummarizeNewMergeRequestService < ::Llm::BaseService
        private

        def perform
          if ::Ai::AmazonQ.connected?
            perform_amazon_q_completion
          else
            schedule_completion_worker # Use existing AI Gateway flow
          end
        end

        def ai_action
          :summarize_new_merge_request
        end

        def perform_amazon_q_completion
          completion = ::Gitlab::Llm::AmazonQ::Completions::SummarizeNewMergeRequest.new(prompt_message, options)
          completion.execute
        end

        def valid?
          super &&
            resource.to_ability_name == "merge_request" &&
            resource.draft_notes.authored_by(user).any? &&
            user.can?(:access_summarize_new_merge_request, resource)
        end
      end
    end
  end
end
