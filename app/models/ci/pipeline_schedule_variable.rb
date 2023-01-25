# frozen_string_literal: true

module Ci
  class PipelineScheduleVariable < Ci::ApplicationRecord
    include Ci::HasVariable
    include Ci::RawVariable
    include Ci::HasGroupEncryptionKey

    belongs_to :pipeline_schedule

    alias_attribute :secret_value, :value

    validates :key, presence: true, uniqueness: { scope: :pipeline_schedule_id }

    scope :for_projects, ->(project_ids) do
      joins(:pipeline_schedule).where(ci_pipeline_schedules: { project_id: project_ids })
    end
    scope :for_group_and_descendants, ->(group) { for_projects(group.all_projects.pluck(:id)) }

    def group
      pipeline_schedule.project.group
    end
  end
end
