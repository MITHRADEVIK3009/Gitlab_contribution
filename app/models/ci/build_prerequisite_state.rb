# frozen_string_literal: true

module Ci
  # This model represents context for job validation and mutation
  # from the admission controller.
  class BuildPrerequisiteState < Ci::ApplicationRecord
    include Ci::Partitionable

    belongs_to :build,
      ->(metadata) { in_partition(metadata) },
      class_name: 'Ci::Build',
      partition_foreign_key: :partition_id,
      inverse_of: :validating_state

    self.table_name = 'p_ci_build_prerequisite_states'
    self.primary_key = 'id'
    query_constraints :id, :partition_id
    partitionable scope: :build, partitioned: true
    # TODO: add association to AdmissionController and  table
    # once AdmissionController is implemented fully
    # admission status (either accepted or rejected)
    enum state: { accepted: 0, rejected: 1 }.freeze

    validates :build, presence: true
    validates :project_id, presence: true

    def complete?
      state.nil?
    end

    def complete!
      build.try do |build|
        prereq = build.fetch_prereq(prereq_id)
        prereq.complete!
      rescue StandardError => e
        Gitlab::ErrorTracking.track_exception(e, build_id: prereq.build_id)
        retry_optimistic_lock(self, name: "build_prerequisite_#{prereq.prereq_id}") do
          build.drop(:unmet_prerequisites)
        end
      end
    end
  end
end
