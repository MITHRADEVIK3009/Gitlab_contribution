# frozen_string_literal: true

module Ci
  class RotateProjectEncryptionKeysWorker
    include ::ApplicationWorker

    feature_category :pipeline_composition
    idempotent!

    def perform(project_id)
      project = ::Project.find(project_id)
      Ci::RotateProjectEncryptionKeysService.new(project).execute
    end
  end
end
