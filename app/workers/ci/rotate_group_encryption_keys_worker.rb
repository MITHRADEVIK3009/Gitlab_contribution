# frozen_string_literal: true

module Ci
  class RotateGroupEncryptionKeysWorker
    include ::ApplicationWorker

    feature_category :pipeline_composition
    idempotent!

    def perform(group_id)
      group = ::Group.find(group_id)
      Ci::RotateGroupEncryptionKeysService.new(group).execute
    end
  end
end
