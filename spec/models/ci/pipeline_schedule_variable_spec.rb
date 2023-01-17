# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Ci::PipelineScheduleVariable do
  subject { build(:ci_pipeline_schedule_variable) }

  it_behaves_like "CI variable"

  describe 'group encryption key' do
    it 'is null for personal project' do
      expect(subject.group_encryption_key).to be_nil
    end

    it 'is set for group project' do
      group = create(:group)
      key = create(:ci_group_encryption_key, group: group)
      schedule = create(:ci_pipeline_schedule, project: create(:project, namespace: group))
      variable = create(:ci_pipeline_schedule_variable, pipeline_schedule: schedule)

      expect(variable.group_encryption_key).to eq(key)
    end
  end
end
