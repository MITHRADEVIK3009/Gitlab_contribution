# frozen_string_literal: true

module API
  module Integrations
    module AdmissionController
      class Response < ::API::Base
        # handle admin controller response and
        # coordinate information into build
        feature_category :integrations

        before { authenticate! }

        namespace :integrations do
          namespace :admission_controller do
            resource :response do
              desc 'Controls job runner selection' do
                detail 'Ensures selected runners have appropriate resources'
                success ::API::Entities::BasicSuccess
                failure [
                  { code: 400, message: 'Bad request' },
                  { code: 401, message: 'Unauthorized' },
                  { code: 403, message: 'Forbidden' },
                  { code: 404, message: 'Not found' }
                ]
                tags %w[admission_controller]
              end
              params do
                requires :id, type: String, desc: 'job id corresponding to admission validation'
                requires :admission, type: String, values: [:accepted, :rejected], desc: 'Job admission status'
                optional :reason, type: String, desc: 'Reason for admission status'
                optional :accepted, type: Array, desc: 'Admission acceptance requirements' do
                  optional :tags, type: Array, desc: 'Tag modifications for job selection on runners' do
                    optional :additions, type: Array, desc: 'Tags to be added to current job tag list'
                    optional :removals, type: Array, desc: 'Tags to be removed from current job tag list'
                    at_least_one_of :additions, :removals
                  end
                  optional :runners, type: Array, desc: 'Runner ids over which to scope runner selection of job' do
                    optional :allowed_ids, type: Array, desc: 'The only runner ids for which a job is able to match'
                    optional :denied_ids, type: Array, desc: 'Runner ids for which the job cannot match'
                    at_least_one_of :allowed_ids, :denied_ids
                  end
                end
              end
              post ':project_id/:job_id' do
                Ci::AdmissionResponseService.new(params[id], declared_params).execute
              end
            end
          end
        end
      end
    end
  end
end
