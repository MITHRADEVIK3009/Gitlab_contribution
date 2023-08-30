# frozen_string_literal: true

module Ci
  # This model represents context for job validation and mutation
  # from the admission controller.
  class BuildValidatingState < Ci::ApplicationRecord
    include Ci::Partitionable
    include SafelyChangeColumnDefault

    columns_changing_default :partition_id

    belongs_to :build, class_name: 'Ci::Build', inverse_of: :validating_state

    partitionable scope: :build
    # TODO: add association to AdmissionController and  table
    # once AdmissionController is implemented fully

    # admission status (either accepted or rejected)
    enum state: { accepted: 0, rejected: 1 }.freeze

    validates :build, presence: true
  end
end
