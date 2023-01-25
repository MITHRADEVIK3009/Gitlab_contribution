# frozen_string_literal: true

require 'spec_helper'

# rubocop:disable RSpec/MultipleMemoizedHelpers

RSpec.describe Ci::RotateProjectEncryptionKeysService, feature_category: :pipeline_composition do
  let_it_be(:group) { create(:group) }
  let_it_be(:old_group) { create(:group) }
  let_it_be(:project, reload: true) { create(:project, group: group) }
  let_it_be(:pipeline) { create(:ci_pipeline, project: project) }
  let_it_be(:pipeline_schedule) { create(:ci_pipeline_schedule, project: project) }
  let_it_be(:pipeline_build) { create(:ci_build, pipeline: pipeline) }
  let_it_be(:sub_group) { create(:group, parent: group) }
  let_it_be(:sub_project) { create(:project, group: sub_group) }
  let_it_be(:sub_project_build) { create(:ci_build, project: sub_project) }

  let(:project_variable) { create(:ci_variable, project: project) }
  let(:sub_project_variable) { create(:ci_variable, project: sub_project) }
  let(:group_variable) { create(:ci_group_variable, group: group) }
  let(:job_variable) { create(:ci_job_variable, job: pipeline_build) }
  let(:sub_project_job_variable) { create(:ci_job_variable, job: sub_project_build) }
  let(:pipeline_variable) { create(:ci_pipeline_variable, pipeline: pipeline) }
  let(:pipeline_schedule_variable) do
    create(:ci_pipeline_schedule_variable, pipeline_schedule: pipeline_schedule)
  end

  let!(:affected_variables) do
    [
      project_variable,
      job_variable,
      pipeline_variable,
      pipeline_schedule_variable
    ]
  end

  let!(:unaffected_variables) do
    [
      group_variable,
      sub_project_variable,
      sub_project_job_variable
    ]
  end

  let(:service) { described_class.new(project) }

  before do
    stub_const("Ci::BaseRotateEncryptionKeysService::BATCH_SIZE", 100)
  end

  describe '#execute' do
    context 'without encryption keys' do
      it 'does nothing when new root group has no encryption keys' do
        recorder = ActiveRecord::QueryRecorder.new { service.execute }
        expect(recorder.log.grep(/^UPDATE/).size).to eq(0)

        expect_variables_encryption_key(affected_variables, nil)
        expect_variables_encryption_key(unaffected_variables, nil)
      end

      it 'sets keys when new root group has encryption keys' do
        key = create(:ci_group_encryption_key, group: group)
        unaffected_variables.each do |variable|
          variable.update!(group_encryption_key: key)
        end

        recorder = ActiveRecord::QueryRecorder.new { service.execute }
        expect(recorder.log.grep(/^UPDATE/).size).to eq(affected_variables.size)

        expect_variables_encryption_key(affected_variables, key)
        expect_variables_encryption_key(unaffected_variables, key)
      end
    end

    context 'with encryption keys' do
      before do
        old_key = create(:ci_group_encryption_key, group: old_group)
        affected_variables.each do |variable|
          variable.update!(group_encryption_key: old_key)
        end
      end

      it 'clears keys when new root group has no encryption keys' do
        service.execute

        expect_variables_encryption_key(affected_variables, nil)
        expect_variables_encryption_key(unaffected_variables, nil)
      end

      it 'updates keys when new root group has encryption keys' do
        key = create(:ci_group_encryption_key, group: group)
        unaffected_variables.each do |variable|
          variable.update!(group_encryption_key: key)
        end

        recorder = ActiveRecord::QueryRecorder.new { service.execute }
        expect(recorder.log.grep(/^UPDATE/).size).to eq(affected_variables.size)

        expect_variables_encryption_key(affected_variables, key)
        expect_variables_encryption_key(unaffected_variables, key)
      end

      it 'does nothing when root group stays the same' do
        key = create(:ci_group_encryption_key, group: group)
        (affected_variables + unaffected_variables).each do |variable|
          variable.update!(group_encryption_key: key)
        end

        recorder = ActiveRecord::QueryRecorder.new { service.execute }
        expect(recorder.log.grep(/^UPDATE/).size).to eq(0)

        expect_variables_encryption_key(affected_variables, key)
        expect_variables_encryption_key(unaffected_variables, key)
      end

      context 'when moved to user namespace' do
        let_it_be(:project) { create(:project, namespace: create(:namespace)) }
        let_it_be(:pipeline) { create(:ci_pipeline, project: project) }
        let_it_be(:pipeline_schedule) { create(:ci_pipeline_schedule, project: project) }
        let_it_be(:pipeline_build) { create(:ci_build, pipeline: pipeline) }

        it 'clears keys' do
          service.execute

          expect_variables_encryption_key(affected_variables, nil)
          expect_variables_encryption_key(unaffected_variables, nil)
        end
      end
    end
  end

  def expect_variables_encryption_key(variables, key)
    variables.each do |variable|
      expect(variable.reload.group_encryption_key).to eq(key)
    end
  end
end

# rubocop:enable RSpec/MultipleMemoizedHelpers
