# frozen_string_literal: true

module Ci
  class PipelineScheduleVariable < Ci::ApplicationRecord
    include Ci::HasVariable
    include Ci::RawVariable
    include Ci::HasGroupEncryptionKey

    belongs_to :pipeline_schedule

    alias_attribute :secret_value, :value

    validates :key, presence: true, uniqueness: { scope: :pipeline_schedule_id }

    scope :for_group_and_descendants, ->(group) do
      joins(:pipeline_schedule).where(ci_pipeline_schedules: { project_id: group.all_projects.pluck(:id) })
    end

    def group
      pipeline_schedule.project.group
    end
  end
end
