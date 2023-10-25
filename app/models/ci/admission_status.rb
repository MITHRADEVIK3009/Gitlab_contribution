# frozen_string_literal: true

module Ci
  class AdmissionStatus < Ci::ApplicationRecord
    include Ci::Partitionable

    attr_reader :reason, :status

    has_one :tag_mutations, class: "Ci::TagMutation"

    def assign_reason(admission_reason, status)
      @reason = admission_reason
      @status = status
    end
  end
end
