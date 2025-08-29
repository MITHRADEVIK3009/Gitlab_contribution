# frozen_string_literal: true

module Llm
  class SummarizeNewMergeRequestService < ::Llm::BaseService
    def valid?
      super &&
        resource.is_a?(Project) &&
        user.can?(:access_summarize_new_merge_request, resource)
    end

    private

    def ai_action
      :summarize_new_merge_request
    end

    def perform_amazon_q_completion
      completion = ::Gitlab::Llm::AmazonQ::Completions::SummarizeNewMergeRequest.new(prompt_message, options)
      completion.execute
    end

    def perform
      if ::Ai::AmazonQ.connected?
        perform_amazon_q_completion
      else
        schedule_completion_worker # Use existing AI Gateway flow
      end
    end
  end
end
