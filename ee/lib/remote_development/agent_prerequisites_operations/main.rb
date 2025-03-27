# frozen_string_literal: true

module RemoteDevelopment
  module AgentPrerequisitesOperations
    class Main
      include Messages
      extend Gitlab::Fp::MessageSupport

      # @param [Hash] context
      # @return [Hash]
      # @raise [Gitlab::Fp::UnmatchedResultError]
      def self.main(context)
        initial_result = Gitlab::Fp::Result.ok(context)

        result =
          initial_result
            .map(Fetcher.methods(:fetch))

        { status: :success, payload: result[:response_payload] }
      end
    end
  end
end
