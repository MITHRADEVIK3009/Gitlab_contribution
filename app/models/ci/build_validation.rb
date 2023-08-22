# frozen_string_literal: true

module Ci
  # This model represents context for job validation and mutation
  # from the admission controller.
  class BuildValidation < Ci::ApplicationRecord
    include Ci::Partitionable
    include SafelyChangeColumnDefault

    columns_changing_default :partition_id

    partitionable scope: :build

    belongs_to :build, class_name: 'Ci::Build'
    # TODO: add association to validation table
    # once AdmissionController is implemented fully
  end
end
