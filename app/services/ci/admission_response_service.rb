# frozen_string_literal: true

module Ci
  class AdmissionResponseService
    def initialize(build_id, params)
      @build = Ci::Build.find_by_id(build_id)
      @reason = params.fetch(:reason, nil)
      @admission = params.fetch(:admission, nil)
      @accepted = params.fetch(:accepted, nil)
    end

    def admission_failed!(reason: :unknown_admission_failure)
      unless reason == :unknown_admission_failure
        build.update_admission_reason(reason, :rejection)
      end
      # TODO (john.parent@kitware.com): Find better exit code
      build.drop_with_exit_code!(:admission_rejected, 1)
    end

    def admission_accepted!(params: :no_context, reason: :no_reason)
      unless params == :no_context
        accepted = params.fetch(:accepted, nil)
        if accepted
          tags = accepted.fetch(:tags, nil)
          runners = accepted.fetch(:runners, nil)
          unless tags.nil?
            build.update_tag_list(tags)
          end
          unless runners.nil?
            build.update_runner_matching_criteria(runners)
          end
        end
      end
      unless reason == :no_reason
        build.update_admission_reason(reason, :acceptance)
      end
      build.enqueue_preparing!
    end

    def execute
      if @admission == :denied
        admission_failed!(reason: reason)
      else
        admission_accepted!(params: accepted, reason: reason)
      end
    end
  end
end
