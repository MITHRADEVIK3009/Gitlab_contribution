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

    scope :for_projects, ->(project_ids) { joins(:pipeline).where(ci_pipelines: { project_id: project_ids }) }
    scope :for_group_and_descendants, ->(group) { for_projects(group.all_projects.pluck(:id)) }

    def hook_attrs
      { key: key, value: value }
    end

    def group
      pipeline.project.group
    end
  end
end
