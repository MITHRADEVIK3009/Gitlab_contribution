# frozen_string_literal: true

require 'spec_helper'

# rubocop:disable RSpec/MultipleMemoizedHelpers

RSpec.describe Ci::RotateGroupEncryptionKeysService, feature_category: :pipeline_composition do
  let(:service) { described_class.new(group: group) }

  describe '#execute' do
    let_it_be(:group, reload: true) { create(:group) }
    let_it_be(:sub_group, refind: true) { create(:group, parent: group) }
    let_it_be(:sub_sub_group) { create(:group, parent: sub_group) }
    let_it_be(:other_group, reload: true) { create(:group) }
    let_it_be(:project) { create(:project, group: group) }
    let_it_be(:sub_project) { create(:project, group: sub_group) }
    let_it_be(:sub_sub_project) { create(:project, group: sub_sub_group) }
    let_it_be(:other_project) { create(:project, group: other_group) }
    let_it_be(:pipeline) { create(:ci_pipeline, project: project) }
    let_it_be(:pipeline_schedule) { create(:ci_pipeline_schedule, project: project) }
    let_it_be(:pipeline_build) { create(:ci_build, pipeline: pipeline) }
    let_it_be(:sub_project_build) { create(:ci_build, project: sub_project) }
    let_it_be(:sub_sub_project_build) { create(:ci_build, project: sub_sub_project) }

    let_it_be_with_reload(:project_variable) { create(:ci_variable, project: project) }
    let_it_be_with_reload(:sub_project_variable) { create(:ci_variable, project: sub_project) }
    let_it_be_with_reload(:sub_sub_project_variable) { create(:ci_variable, project: sub_sub_project) }
    let_it_be_with_reload(:group_variable) { create(:ci_group_variable, group: group) }
    let_it_be_with_reload(:sub_group_variable) { create(:ci_group_variable, group: sub_group) }
    let_it_be_with_reload(:sub_sub_group_variable) { create(:ci_group_variable, group: sub_sub_group) }
    let_it_be_with_reload(:job_variable) { create(:ci_job_variable, job: pipeline_build) }
    let_it_be_with_reload(:sub_project_job_variable) { create(:ci_job_variable, job: sub_project_build) }
    let_it_be_with_reload(:sub_sub_project_job_variable) { create(:ci_job_variable, job: sub_sub_project_build) }
    let_it_be_with_reload(:pipeline_variable) { create(:ci_pipeline_variable, pipeline: pipeline) }
    let_it_be_with_reload(:pipeline_schedule_variable) do
      create(:ci_pipeline_schedule_variable, pipeline_schedule: pipeline_schedule)
    end

    let_it_be_with_reload(:other_group_variable) { create(:ci_group_variable, group: other_group) }
    let_it_be_with_reload(:other_project_variable) { create(:ci_variable, project: other_project) }

    let!(:affected_variables) do
      [
        project_variable,
        sub_project_variable,
        sub_sub_project_variable,
        group_variable,
        sub_group_variable,
        sub_sub_group_variable,
        job_variable,
        sub_project_job_variable,
        sub_sub_project_job_variable,
        pipeline_variable,
        pipeline_schedule_variable
      ]
    end

    let!(:unaffected_variables) do
      [other_group_variable, other_project_variable]
    end

    it 'creates first group_encryption_key' do
      key = create(:ci_group_encryption_key, group: group)
      service.execute

      expect(project_variable.reload.send(:encryption_key)).to eq(key.secret)
      expect(project_variable.value).to eq('VARIABLE_VALUE')

      expect_variables_encryption_key(affected_variables, key)
      expect_variables_encryption_key(unaffected_variables, nil)
      expect(group.reload.group_encryption_keys).to eq([key])
    end

    context 'with previous encryption keys' do
      before do
        prev_key = create(:ci_group_encryption_key, group: group)
        affected_variables.each { |v| v.update!(group_encryption_key: prev_key) }
        pipeline_variable.update!(group_encryption_key: nil)
        another_key = create(:ci_group_encryption_key, group: group)
        job_variable.update!(group_encryption_key: another_key)
        empty_key = group.group_encryption_keys.create!(secret: '')
        sub_group_variable.update!(group_encryption_key: empty_key)
      end

      it 'updates existing group_encryption_key' do
        key = create(:ci_group_encryption_key, group: group)
        recorder = ActiveRecord::QueryRecorder.new { service.execute }
        expect(recorder.log.grep(/^UPDATE/).size).to eq(affected_variables.size)

        expect_variables_encryption_key(affected_variables, key)
        expect_variables_encryption_key(unaffected_variables, nil)
        expect(group.reload.group_encryption_keys).to eq([key])
      end

      it 'clears existing group_encryption_key' do
        key = group.group_encryption_keys.create!(secret: ' ')
        service.execute

        expect_variables_encryption_key(affected_variables, key)
        expect_variables_encryption_key(unaffected_variables, nil)
        expect(group.reload.group_encryption_keys).to eq([key])
      end
    end

    context 'without key change' do
      it 'does nothing' do
        prev_key = create(:ci_group_encryption_key, group: group)
        affected_variables.each { |v| v.update!(group_encryption_key: prev_key) }

        recorder = ActiveRecord::QueryRecorder.new { service.execute }
        expect(recorder.log.grep(/^UPDATE/).size).to eq(0)

        expect_variables_encryption_key(affected_variables, prev_key)
        expect_variables_encryption_key(unaffected_variables, nil)
        expect(group.reload.group_encryption_keys).to eq([prev_key])
      end
    end

    describe 'after move' do
      let(:service) { described_class.new(group: sub_group) }

      let!(:affected_variables) do
        [
          sub_project_variable,
          sub_sub_project_variable,
          sub_group_variable,
          sub_sub_group_variable,
          sub_project_job_variable,
          sub_sub_project_job_variable
        ]
      end

      let!(:unaffected_variables) do
        [
          project_variable,
          group_variable,
          job_variable,
          pipeline_variable,
          pipeline_schedule_variable,
          other_group_variable,
          other_project_variable
        ]
      end

      context 'for sub group' do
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

            service.execute

            expect_variables_encryption_key(affected_variables, key)
            expect_variables_encryption_key(unaffected_variables, key)
          end

          it 'does nothing when group itself became root' do
            change_sub_group_parent(nil)

            recorder = ActiveRecord::QueryRecorder.new { service.execute }
            expect(recorder.log.grep(/^UPDATE/).size).to eq(0)

            expect_variables_encryption_key(affected_variables, nil)
            expect_variables_encryption_key(unaffected_variables, nil)
            expect(sub_group.reload.group_encryption_keys).to eq([])
          end
        end

        context 'with inherited encryption keys' do
          before do
            other_key = create(:ci_group_encryption_key, group: other_group)
            affected_variables.each do |variable|
              variable.update!(group_encryption_key: other_key)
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

            service.execute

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

          it 'clears keys when group itself became root' do
            change_sub_group_parent(nil)
            key = create(:ci_group_encryption_key, group: group)
            unaffected_variables.each do |variable|
              variable.update!(group_encryption_key: key)
            end

            service.execute

            expect_variables_encryption_key(affected_variables, nil)
            expect_variables_encryption_key(unaffected_variables, key)
            expect(sub_group.reload.group_encryption_keys).to eq([])
          end
        end
      end

      context 'for previous root group' do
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

            service.execute

            expect_variables_encryption_key(affected_variables, key)
            expect_variables_encryption_key(unaffected_variables, key)
          end
        end

        context 'with encryption keys' do
          before do
            key = build(:ci_group_encryption_key, group: sub_group)
            # Normally, encryption keys cannot be created for sub groups.
            # Therefore, save without validation.
            key.save(validate: false) # rubocop:disable Rails/SaveBang
            affected_variables.each do |variable|
              variable.update!(group_encryption_key: key)
            end
          end

          it 'clears keys when new root group has no encryption keys' do
            service.execute

            expect_variables_encryption_key(affected_variables, nil)
            expect_variables_encryption_key(unaffected_variables, nil)
            expect(sub_group.reload.group_encryption_keys).to eq([])
          end

          it 'updates keys when new root group has encryption keys' do
            key = create(:ci_group_encryption_key, group: group)
            unaffected_variables.each do |variable|
              variable.update!(group_encryption_key: key)
            end

            service.execute

            expect_variables_encryption_key(affected_variables, key)
            expect_variables_encryption_key(unaffected_variables, key)
            expect(sub_group.reload.group_encryption_keys).to eq([])
          end
        end
      end

      def change_sub_group_parent(parent)
        sub_group.update!(parent: parent)
        sub_group.clear_memoization(:root_ancestor)
        sub_group.clear_memoization(:self_and_ancestors_ids)
        sub_group.reload
      end
    end

    describe 'benchmark' do
      it 'takes less than 1 minute for 10500 variables' do
        skip('Skipped. To run set env variable BENCHMARK=1') unless ENV.key?('BENCHMARK')

        groups = [group, sub_group, sub_sub_group]
        projects = [project, sub_project, sub_sub_project]
        150.times { create(:ci_group_variable, group: groups.sample) }
        250.times { create(:ci_variable, project: projects.sample) }
        10.times do
          pipeline = create(:ci_pipeline, project: projects.sample)
          create_list(:ci_pipeline_variable, 10, pipeline: pipeline)
          100.times do
            job = create(:ci_build, pipeline: pipeline)
            create_list(:ci_job_variable, 10, job: job)
          end
        end

        create(:ci_group_encryption_key, group: group)
        key = create(:ci_group_encryption_key, group: group)

        seconds = Benchmark.realtime { service.execute }
        expect(seconds).to be <= 1.minute.to_i

        expect(group.reload.group_encryption_keys).to eq([key])
      end
    end
  end

  describe 'parallel', :delete do
    it 'uses latest key in multiple runs' do
      stub_const("#{described_class}::BATCH_SIZE", 4)

      group = create(:group)
      project = create(:project, group: group)
      sub_group = create(:group, parent: group)
      sub_project = create(:project, group: sub_group)
      pipeline = create(:ci_pipeline, project: project)

      variables = []
      variables += Array.new(6) { create(:ci_group_variable, group: rand > 0.5 ? group : sub_group) }
      variables += Array.new(10) { create(:ci_variable, project: rand > 0.5 ? project : sub_project) }
      variables += create_list(:ci_pipeline_variable, 8, pipeline: pipeline)

      work = -> { described_class.new(group: ::Group.find(group.id)).execute }

      create(:ci_group_encryption_key, group: group, created_at: 20.seconds.ago)
      t1 = Thread.start(&work)
      sleep 0.05 # allow thread to start some work with new key

      create(:ci_group_encryption_key, group: group, secret: ' ', created_at: 10.seconds.ago)
      t2 = Thread.start(&work)
      sleep 0.05 # allow thread to start some work with newer key

      key = create(:ci_group_encryption_key, group: group)
      t3 = Thread.start(&work)

      [t1, t2, t3].each(&:join)

      expect_variables_encryption_key(variables, key)
      expect(group.reload.group_encryption_keys).to eq([key])
    end
  end

  def expect_variables_encryption_key(variables, key)
    variables.each do |variable|
      expect(variable.reload.group_encryption_key).to eq(key)
    end
  end
end

# rubocop:enable RSpec/MultipleMemoizedHelpers
