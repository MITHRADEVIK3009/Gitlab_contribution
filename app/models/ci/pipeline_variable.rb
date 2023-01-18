# frozen_string_literal: true

module Ci
  class PipelineVariable < Ci::ApplicationRecord
    include Ci::Partitionable
    include Ci::HasVariable
    include Ci::RawVariable
    include Ci::HasGroupEncryptionKey

    belongs_to :pipeline

    partitionable scope: :pipeline

    alias_attribute :secret_value, :value

    validates :key, :pipeline, presence: true

    scope :for_group_and_descendants, ->(group) do
      joins(:pipeline).where(ci_pipelines: { project_id: group.all_projects.pluck(:id) })
    end

    def hook_attrs
      { key: key, value: value }
    end

    def group
      pipeline.project.group
    end
  end
end
