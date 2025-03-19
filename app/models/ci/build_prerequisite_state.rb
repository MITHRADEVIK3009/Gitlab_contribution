# frozen_string_literal: true

module Ci
  # This model represents context for job validation and mutation
  # from the admission controller.
  class BuildPrerequisiteState < Ci::ApplicationRecord
    include Ci::Partitionable

    belongs_to :build,
      ->(prerequisite_state) { in_partition(prerequisite_state) },
      class_name: 'Ci::Build',
      partition_foreign_key: :partition_id,
      inverse_of: :prerequisite_state

    self.table_name = 'p_ci_build_prerequisite_states'
    self.primary_key = 'build_id'
    query_constraints :build_id, :partition_id
    partitionable scope: :build, partitioned: true
    # TODO: add association to AdmissionController and  table
    # once AdmissionController is implemented fully
    # admission status (either accepted or rejected)
    enum :state, { accepted: 0, rejected: 1 }.freeze

    validates :build, presence: true
    validates :project_id, presence: true

    def complete?
      state.present?
    end

    def complete!
      prereq = build.fetch_prereq(prereq_type)
      prereq.complete!
      # attempt to transition as each prereq completes
      build.enqueue_preparing!
    end
  end
end
