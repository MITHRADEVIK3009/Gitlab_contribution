# frozen_string_literal: true

module Ci
  class BuildPrerequisiteWorker # rubocop:disable Scalability/IdempotentWorker -- worker has context
    include ApplicationWorker

    data_consistency :always # rubocop:disable SidekiqLoadBalancing/WorkerDataConsistency -- data needs to be updated actively

    sidekiq_options retry: 3
    include PipelineQueue

    queue_namespace :pipeline_processing
    feature_category :continuous_integration

    def perform(build_id, prereq_id)
      Ci::Build.find_by_id(build_id).try do |build|
        build.fetch_prereq(prereq_id).complete!
      rescue StandardError => e
        Gitlab::ErrorTracking.track_exception(e, build_id: build_id)
        # TODO (john.parent): Do we need to handle race conditions here
        # if another prereq fails? Probably
        build.drop(:unmet_prerequisites)
      end
    end
  end
end
