# frozen_string_literal: true

module Resolvers
  module Ci
    class RunnerManagersResolver < BaseResolver
      include Gitlab::Graphql::Authorize::AuthorizeResource

      type ::Types::Ci::RunnerManagerType.connection_type, null: true

      authorize :read_runner
      authorizes_object!

      argument :status, ::Types::Ci::RunnerStatusEnum,
        required: false,
        description: 'Filter runner managers by status.'

      alias_method :runner, :object

      def resolve(status: nil)
        BatchLoader::GraphQL.for(runner.id).batch(key: :runner_managers) do |runner_ids, loader|
          runner_managers_by_runner_id =
            ::Ci::RunnerManagersFinder
              .new(runner: runner, params: { status: status })
              .execute
              .order_id_desc
              .group_by(&:runner_id)

          runner_ids.each do |runner_id|
            runner_managers = Array.wrap(runner_managers_by_runner_id[runner_id])
            loader.call(runner_id, runner_managers)
          end
        end
      end
    end
  end
end
