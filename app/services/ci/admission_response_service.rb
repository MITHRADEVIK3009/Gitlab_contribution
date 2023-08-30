# frozen_string_literal: true

module Ci
  class AdmissionResponseService
    def initialize(build_id, params)
      @build = Ci::Build.find_by_id(build_id)
      @reason = params.fetch(:reason, nil)
      @admission = params.fetch(:admission, nil)
      @accepted = params.fetch(:accepted, nil)
    end

    def execute
      if @admission == :denied
        build.admission_failed!(reason: reason)
      else
        build.admission_accepted!(params: accepted, reason: reason)
      end
    end
  end
end
