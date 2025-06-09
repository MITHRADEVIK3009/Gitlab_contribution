# frozen_string_literal: true

module Ci
  class BuildPrerequisiteWorker # rubocop:disable Scalability/IdempotentWorker -- Worker is expected non idempotent
    include ApplicationWorker
    include Gitlab::OptimisticLocking

    data_consistency :always # rubocop:disable SidekiqLoadBalancing/WorkerDataConsistency -- Should not sync stale

    sidekiq_options retry: true
    include PipelineQueue

    queue_namespace :pipeline_processing
    feature_category :continuous_integration

    def perform(prereq_id)
      prereq = Ci::BuildPrerequisiteState.find(prereq_id) # rubocop:disable Gitlab/NoFindInWorkers -- Need to use find or find_by both are prevented by cop
      return if prereq.blank?

      prereq.complete!
    rescue StandardError => e
      Gitlab::ErrorTracking.track_exception(e, build_id: prereq.build_id)
      retry_optimistic_lock(prereq, name: "build_prerequisite_#{prereq.build.name}") do
        prereq.build.drop(:unmet_prerequisites)
      end
    end
  end
end
