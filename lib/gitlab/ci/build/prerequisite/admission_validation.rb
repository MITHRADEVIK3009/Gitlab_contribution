# frozen_string_literal: true

module Gitlab
  module Ci
    module Build
      module Prerequisite
        class AdmissionValidation < Base
          attr_reader :build

          def initialize(build)
            @build = build
          end

          def unmet?
            # Should return True if admission controller
            # has not returned, or if admission controller
            # rejected job
            # if admission controller feature is not enabled
            # or there is no admission controller
            # this is "met"
            runner_admission_active? &&
              admission_invalid?
          end

          def satisfy_prerequisite
            return unless unmet?

            kickoff_validation
          end

          def kickoff_validation
            # TODO (john.parent): dispatch webhook payload
            nil
          end

          def runner_admission_active?
            build.admission_controller_enabled_present?
          end

          def admission_invalid?
            build.admission.valid?
          end
        end
      end
    end
  end
end
