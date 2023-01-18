# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Ci::RotateGroupEncryptionKeysService, feature_category: :pipeline_authoring do
  let(:service) { described_class.new(group: group) }

  let!(:group) { create(:group) }
  let!(:subgroup) { create(:group, parent: group) }
  let!(:other_group) { create(:group) }
  let!(:project) { create(:project, group: group) }
  let!(:subproject) { create(:project, group: subgroup) }
  let!(:other_project) { create(:project, group: other_group) }
  let!(:pipeline) { create(:ci_pipeline, project: project) }
  let!(:pipeline_schedule) { create(:ci_pipeline_schedule, project: project) }

  let!(:project_variable) { create(:ci_variable, project: project) }
  let!(:subproject_variable) { create(:ci_variable, project: subproject) }
  let!(:group_variable) { create(:ci_group_variable, group: group) }
  let!(:subgroup_variable) { create(:ci_group_variable, group: subgroup) }
  let!(:job_variable) { create(:ci_job_variable, job: create(:ci_build, pipeline: pipeline)) }
  let!(:subproject_job_variable) { create(:ci_job_variable, job: create(:ci_build, project: subproject)) }
  let!(:pipeline_variable) { create(:ci_pipeline_variable, pipeline: pipeline) }
  let!(:pipeline_schedule_variable) do
    create(:ci_pipeline_schedule_variable, pipeline_schedule: pipeline_schedule)
  end

  let!(:other_group_variable) { create(:ci_group_variable, group: other_group) }
  let!(:other_project_variable) { create(:ci_variable, project: other_project) }

  let!(:variables) do
    [
      project_variable,
      subproject_variable,
      group_variable,
      subgroup_variable,
      job_variable,
      subproject_job_variable,
      pipeline_variable,
      pipeline_schedule_variable
    ]
  end

  let!(:other_variables) do
    [other_group_variable, other_project_variable]
  end

  describe '#execute' do
    it 'creates first group_encryption_key' do
      key = create(:ci_group_encryption_key, group: group)
      service.execute

      expect(project_variable.reload.send(:encryption_key)).to eq(key.secret)
      expect(project_variable.value).to eq('VARIABLE_VALUE')
      variables.each do |variable|
        expect(variable.reload.group_encryption_key).to eq(key)
      end
      other_variables.each do |variable|
        expect(variable.reload.group_encryption_key).to be_nil
      end
      expect(group.reload.group_encryption_keys).to eq([key])
    end

    context 'with previous encryption keys' do
      before do
        prev_key = create(:ci_group_encryption_key, group: group)
        variables.each { |v| v.update!(group_encryption_key: prev_key) }
        pipeline_variable.update!(group_encryption_key: nil)
        another_key = create(:ci_group_encryption_key, group: group)
        job_variable.update!(group_encryption_key: another_key)
        empty_key = create(:ci_group_encryption_key, group: group, secret: '')
        subgroup_variable.update!(group_encryption_key: empty_key)
      end

      it 'updates existing group_encryption_key' do
        key = create(:ci_group_encryption_key, group: group)
        recorder = ActiveRecord::QueryRecorder.new { service.execute }
        expect(recorder.log.grep(/^UPDATE/).size).to eq(variables.size)

        variables.each do |variable|
          expect(variable.reload.group_encryption_key).to eq(key)
        end
        other_variables.each do |variable|
          expect(variable.reload.group_encryption_key).to be_nil
        end
        expect(group.reload.group_encryption_keys).to eq([key])
      end

      it 'clears existing group_encryption_key' do
        key = group.group_encryption_keys.create!(secret: ' ')
        service.execute

        variables.each do |variable|
          expect(variable.reload.group_encryption_key).to eq(key)
        end
        other_variables.each do |variable|
          expect(variable.reload.group_encryption_key).to be_nil
        end
        expect(group.reload.group_encryption_keys).to eq([key])
      end

      it 'uses latest key in multiple parallel runs', :delete do
        stub_const("#{described_class}::BATCH_SIZE", 5)

        group.group_encryption_keys.each { |k| k.update_column(:created_at, 1.month.ago) }
        10.times { variables << create(:ci_variable, project: rand > 0.5 ? project : subproject) }

        work = -> do
          described_class.new(group: ::Group.find(group.id)).execute
        end

        create(:ci_group_encryption_key, group: group, created_at: 20.seconds.ago)
        t1 = Thread.start(&work)
        sleep 0.05 # allow thread to start some work with new key

        create(:ci_group_encryption_key, group: group, secret: ' ', created_at: 10.seconds.ago)
        t2 = Thread.start(&work)
        sleep 0.05 # allow thread to start some work with newer key

        key = create(:ci_group_encryption_key, group: group)
        t3 = Thread.start(&work)

        [t1, t2, t3].each(&:join)

        variables.each do |variable|
          expect(variable.reload.group_encryption_key).to eq(key)
        end
        other_variables.each do |variable|
          expect(variable.reload.group_encryption_key).to be_nil
        end
        expect(group.reload.group_encryption_keys).to eq([key])
      end
    end

    context 'without key change' do
      it 'does nothing' do
        prev_key = create(:ci_group_encryption_key, group: group)
        variables.each { |v| v.update!(group_encryption_key: prev_key) }

        recorder = ActiveRecord::QueryRecorder.new { service.execute }
        expect(recorder.log.grep(/^UPDATE/).size).to eq(0)

        variables.each do |variable|
          expect(variable.reload.group_encryption_key).to eq(prev_key)
        end
        other_variables.each do |variable|
          expect(variable.reload.group_encryption_key).to be_nil
        end
        expect(group.reload.group_encryption_keys).to eq([prev_key])
      end
    end

    xit 'takes less than 1 minute for 10500 variables' do
      150.times { create(:ci_group_variable, group: rand > 0.5 ? group : subgroup) }
      250.times { create(:ci_variable, project: rand > 0.5 ? project : subproject) }
      10.times do
        pipeline = create(:ci_pipeline, project: rand > 0.5 ? project : subproject)
        create_list(:ci_pipeline_variable, 10, pipeline: pipeline)
        100.times do
          job = create(:ci_build, pipeline: pipeline)
          create_list(:ci_job_variable, 10, job: job)
        end
      end

      create(:ci_group_encryption_key, group: group)
      key = create(:ci_group_encryption_key, group: group)

      puts ms = Benchmark.ms { service.execute }
      expect(ms).to be <= 60000.0

      expect(group.reload.group_encryption_keys).to eq([key])
    end
  end
end
