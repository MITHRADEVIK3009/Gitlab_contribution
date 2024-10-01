# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::Ci::Config::Normalizer do
  let(:job_name) { :rspec }
  let(:job_config) { { script: 'rspec', parallel: parallel_config, name: 'rspec', job_variables: variables_config } }
  let(:config) { { job_name => job_config } }

  describe '.normalize_jobs' do
    subject { described_class.new(config).normalize_jobs }

    shared_examples 'parallel dependencies' do
      context "when job has dependencies on parallelized jobs" do
        let(:config) do
          {
            job_name => job_config,
            other_job: { script: 'echo 1', dependencies: [job_name.to_s] }
          }
        end

        it "parallelizes dependencies" do
          expect(subject[:other_job][:dependencies]).to eq(expanded_job_names)
        end

        it "does not include original job name in #{context}" do
          expect(subject[:other_job][:dependencies]).not_to include(job_name)
        end
      end

      context "when there are dependencies which are both parallelized and not" do
        let(:config) do
          {
            job_name => job_config,
            other_job: { script: 'echo 1' },
            final_job: { script: 'echo 1', dependencies: [job_name.to_s, "other_job"] }
          }
        end

        it "parallelizes dependencies" do
          expect(subject[:final_job][:dependencies]).to include(*expanded_job_names)
        end

        it "includes the regular job in dependencies" do
          expect(subject[:final_job][:dependencies]).to include('other_job')
        end
      end
    end

    shared_examples 'parallel needs' do
      let(:expanded_job_attributes) do
        expanded_job_names.map do |job_name|
          { name: job_name, extra: :key }
        end
      end

      context 'when job has needs on parallelized jobs' do
        let(:config) do
          {
            job_name => job_config,
            other_job: {
              script: 'echo 1',
              needs: {
                job: [
                  { name: job_name.to_s, extra: :key }
                ]
              }
            }
          }
        end

        it 'parallelizes needs' do
          expect(subject.dig(:other_job, :needs, :job)).to eq(expanded_job_attributes)
        end
      end

      context 'when there are dependencies which are both parallelized and not' do
        let(:config) do
          {
            job_name => job_config,
            other_job: {
              script: 'echo 1'
            },
            final_job: {
              script: 'echo 1',
              needs: {
                job: [
                  { name: job_name.to_s, extra: :key },
                  { name: 'other_job', extra: :key }
                ]
              }
            }
          }
        end

        it 'parallelizes dependencies' do
          expect(subject.dig(:final_job, :needs, :job)).to include(*expanded_job_attributes)
        end

        it 'includes the regular job in dependencies' do
          expect(subject.dig(:final_job, :needs, :job)).to include(name: 'other_job', extra: :key)
        end
      end
    end

    shared_examples 'needs:parallel:matrix' do
      let(:expanded_needs_parallel_job_attributes) do
        expanded_needs_parallel_job_names.map do |job_name|
          { name: job_name }
        end
      end

      context 'when job has needs:parallel:matrix on parallelized jobs' do
        let(:config) do
          {
            job_name => job_config,
            other_job: {
              script: 'echo 1',
              needs: {
                job: [
                  { name: job_name.to_s, parallel: needs_parallel_config }
                ]
              }
            }
          }
        end

        it 'parallelizes and only keeps needs specified by needs:parallel:matrix' do
          expect(subject.dig(:other_job, :needs, :job)).to eq(expanded_needs_parallel_job_attributes)
        end
      end
    end

    context 'with parallel config as integer' do
      let(:variables_config) { {} }
      let(:parallel_config) { 5 }

      let(:expanded_job_names) do
        [
          'rspec 1/5',
          'rspec 2/5',
          'rspec 3/5',
          'rspec 4/5',
          'rspec 5/5'
        ]
      end

      it 'does not have original job' do
        is_expected.not_to include(job_name)
      end

      it 'has parallelized jobs' do
        is_expected.to include(*expanded_job_names.map(&:to_sym))
      end

      it 'sets job instance in options' do
        expect(subject.values).to all(include(:instance))
      end

      it 'parallelizes jobs with original config' do
        original_config = config[job_name]
          .except(:name)
          .deep_merge(parallel: { total: parallel_config })

        configs = subject.values.map { |config| config.except(:name, :instance) }

        expect(configs).to all(eq(original_config))
      end

      context 'when the job is not parallelized' do
        let(:job_config) { { script: 'rspec', name: 'rspec' } }

        it 'returns the same hash' do
          is_expected.to eq(config)
        end
      end

      context 'when there is a job with a slash in it' do
        let(:job_name) { :"rspec 35/2" }

        it 'properly parallelizes job names' do
          job_names = [
            :"rspec 35/2 1/5",
            :"rspec 35/2 2/5",
            :"rspec 35/2 3/5",
            :"rspec 35/2 4/5",
            :"rspec 35/2 5/5"
          ]

          is_expected.to include(*job_names)
        end
      end

      it_behaves_like 'parallel dependencies'
      it_behaves_like 'parallel needs'
    end

    context 'with a simple parallel matrix config' do
      let(:variables_config) do
        {
          USER_VARIABLE: 'user value'
        }
      end

      let(:parallel_config) do
        {
          matrix: [
            {
              VAR_1: ['A'],
              VAR_2: %w[B C]
            }
          ]
        }
      end

      let(:expanded_job_names) do
        [
          'rspec: [A, B]',
          'rspec: [A, C]'
        ]
      end

      let(:needs_parallel_config) do
        {
          matrix: [
            {
              VAR_1: ['A'],
              VAR_2: ['C']
            }
          ]
        }
      end

      let(:expanded_needs_parallel_job_names) { ['rspec: [A, C]'] }

      it 'does not have original job' do
        is_expected.not_to include(job_name)
      end

      it 'sets job instance in options' do
        expect(subject.values).to all(include(:instance))
      end

      it 'sets job variables', :aggregate_failures do
        expect(subject.values[0]).to match(
          a_hash_including(job_variables: { VAR_1: 'A', VAR_2: 'B', USER_VARIABLE: 'user value' })
        )

        expect(subject.values[1]).to match(
          a_hash_including(job_variables: { VAR_1: 'A', VAR_2: 'C', USER_VARIABLE: 'user value' })
        )
      end

      it 'parallelizes jobs with original config' do
        configs = subject.values.map do |config|
          config.except(:name, :instance, :job_variables)
        end

        original_config = config[job_name]
          .except(:name, :job_variables)
          .deep_merge(parallel: { total: 2 })

        expect(configs).to all(match(a_hash_including(original_config)))
      end

      it 'has parallelized jobs' do
        is_expected.to include(*expanded_job_names.map(&:to_sym))
      end

      it_behaves_like 'parallel dependencies'
      it_behaves_like 'parallel needs'
      it_behaves_like 'needs:parallel:matrix'
    end

    context 'with a complex parallel matrix config' do
      let(:variables_config) { {} }
      let(:parallel_config) do
        {
          matrix: [
            {
              PLATFORM: ['centos'],
              STACK: %w[ruby python java],
              DB: %w[postgresql mysql]
            },
            {
              PLATFORM: ['ubuntu'],
              PROVIDER: %w[aws gcp]
            }
          ]
        }
      end

      let(:needs_parallel_config) do
        {
          matrix: [
            {
              PLATFORM: ['centos'],
              STACK: %w[ruby python],
              DB: ['postgresql']
            },
            {
              PLATFORM: ['ubuntu'],
              PROVIDER: ['aws']
            }
          ]
        }
      end

      let(:expanded_needs_parallel_job_names) do
        [
          'rspec: [centos, ruby, postgresql]',
          'rspec: [centos, python, postgresql]',
          'rspec: [ubuntu, aws]'
        ]
      end

      let(:expanded_job_names) do
        [
          'rspec: [centos, ruby, postgresql]',
          'rspec: [centos, ruby, mysql]',
          'rspec: [centos, python, postgresql]',
          'rspec: [centos, python, mysql]',
          'rspec: [centos, java, postgresql]',
          'rspec: [centos, java, mysql]',
          'rspec: [ubuntu, aws]',
          'rspec: [ubuntu, gcp]'
        ]
      end

      it_behaves_like 'parallel needs'
      it_behaves_like 'needs:parallel:matrix'
    end

    context 'when parallel config does not matches a factory' do
      let(:variables_config) { {} }
      let(:parallel_config) {}

      it 'does not alter the job config' do
        is_expected.to match(config)
      end
    end

    context 'when jobs config is nil' do
      let(:config) { nil }

      it { is_expected.to eq({}) }
    end

    context "with parallel:matrix variables expansion when feature flag is disabled" do
      before do
        stub_feature_flags(expand_matrix_variables_in_dependencies_and_needs: false)
      end

      let_it_be(:variables_config) { {} }
      let_it_be(:parallel_config) do
        {
          matrix: [
            { PLATFORM: ['centos'], STACK: %w[ruby python java] },
            { OS: ['ubuntu'], PROVIDER: %w[aws gcp] }
          ]
        }
      end

      let_it_be(:dependencies_config) do
        ["rspec: [$PLATFORM, $STACK]"]
      end

      let_it_be(:needs_jobs) do
        [{ name: "rspec: [$PLATFORM, $STACK]" }]
      end

      let_it_be(:needs_parallel_config) do
        { matrix: [{ PLATFORM: ['$PLATFORM'], STACK: ["$STACK"] }] }
      end

      let_it_be(:expanded_needs_parallel_job_names) do
        (0..4).flat_map { |_| "rspec: [$PLATFORM, $STACK]" }
      end

      let_it_be(:dependent_jobs) do
        [
          "rspec: [centos, ruby]",
          "rspec: [centos, python]",
          "rspec: [centos, java]",
          "rspec: [ubuntu, aws]",
          "rspec: [ubuntu, gcp]"
        ]
      end

      let(:config) do
        {
          job_name => job_config,
          job_a: {
            script: 'echo job a',
            parallel: parallel_config,
            dependencies: dependencies_config
          },
          job_b: {
            script: 'echo job b',
            parallel: parallel_config,
            needs: {
              job: needs_jobs
            }
          },
          job_c: {
            script: 'echo job c',
            parallel: parallel_config,
            needs: {
              job: [
                { name: job_name.to_s, parallel: needs_parallel_config }
              ]
            }
          },
          job_d: {
            script: 'echo job d',
            dependencies: [job_name.to_s]
          },
          job_e: {
            script: 'echo job e',
            needs: {
              job: [{ name: job_name.to_s }]
            }
          },
          job_f: {
            script: 'echo job f',
            needs: {
              job: [{ name: job_name.to_s, parallel: parallel_config }]
            }
          }
        }
      end

      it "'dependencies' with matrix variables should stay unexpanded", :aggregate_failures do
        dependent_job = ["rspec: [$PLATFORM, $STACK]"]
        all_jobs = ["job_a: [centos, ruby]", "job_a: [centos, python]", "job_a: [centos, java]"]
        all_jobs.each do |job|
          expect(subject.dig(job.to_sym, :dependencies)).to match_array(dependent_job)
        end
      end

      it "'needs:job' with matrix variables should stay unexpanded", :aggregate_failures do
        dependent_job = "rspec: [$PLATFORM, $STACK]"
        all_jobs = ["job_b: [centos, ruby]", "job_b: [centos, python]", "job_b: [centos, java]"]
        all_jobs.each do |job|
          expect(subject.dig(job.to_sym, :needs, :job)).to match_array([{ name: dependent_job }])
        end
      end

      it "'needs:parallel:matrix' with matrix variables should stay unexpanded", :aggregate_failures do
        dependent_job = "rspec: [$PLATFORM, $STACK]"
        all_jobs = ["job_c: [centos, ruby]", "job_c: [centos, python]", "job_c: [centos, java]"]
        all_jobs.each do |job|
          expect(subject.dig(job.to_sym, :needs, :job)).to match_array([{ name: dependent_job }])
        end
      end

      it "'dependencies' on parallelized job should include all the jobs", :aggregate_failures do
        dependent_jobs.each do |dependent_job|
          expect(subject.dig(:job_d, :dependencies)).to include(dependent_job)
        end
      end

      it "'needs:job' on parallelized job should include all the jobs", :aggregate_failures do
        dependent_jobs.each do |dependent_job|
          expect(subject.dig(:job_e, :needs, :job)).to include({ name: dependent_job })
        end
      end

      it "'needs:parallel:matrix' on parallelized job should include all the jobs", :aggregate_failures do
        dependent_jobs.each do |dependent_job|
          expect(subject.dig(:job_f, :needs, :job)).to include({ name: dependent_job })
        end
      end
    end

    context "with parallel:matrix variables expansion when feature flag is enabled" do
      before do
        stub_feature_flags(expand_matrix_variables_in_dependencies_and_needs: true)
      end

      let_it_be(:variables_config) { {} }
      let_it_be(:parallel_config) do
        {
          matrix: [
            { PLATFORM: ['centos'], STACK: %w[ruby python java] },
            { OS: ['ubuntu'], PROVIDER: %w[aws gcp] }
          ]
        }
      end

      let_it_be(:dependencies_config) do
        ["rspec: [$PLATFORM, $STACK]"]
      end

      let_it_be(:needs_jobs) do
        [{ name: "rspec: [$PLATFORM, $STACK]" }]
      end

      let_it_be(:needs_parallel_config) do
        { matrix: [{ PLATFORM: ['$PLATFORM'], STACK: ["$STACK"] }] }
      end

      let_it_be(:expanded_needs_parallel_job_names) do
        (0..4).flat_map { |_| "rspec: [$PLATFORM, $STACK]" }
      end

      let_it_be(:dependent_jobs) do
        [
          "rspec: [centos, ruby]",
          "rspec: [centos, python]",
          "rspec: [centos, java]",
          "rspec: [ubuntu, aws]",
          "rspec: [ubuntu, gcp]"
        ]
      end

      let(:config) do
        {
          job_name => job_config,
          job_a: {
            script: 'echo job a',
            parallel: parallel_config,
            dependencies: ["rspec: [$PLATFORM, $STACK]"]
          },
          job_b: {
            script: 'echo job b',
            parallel: parallel_config,
            needs: {
              job: needs_jobs
            }
          },
          job_c: {
            script: 'echo job c',
            parallel: parallel_config,
            needs: {
              job: [
                { name: job_name.to_s, parallel: needs_parallel_config }
              ]
            }
          },
          job_d: {
            script: 'echo job d',
            dependencies: [job_name.to_s]
          },
          job_e: {
            script: 'echo job e',
            needs: {
              job: [{ name: job_name.to_s }]
            }
          },
          job_f: {
            script: 'echo job f',
            needs: {
              job: [{ name: job_name.to_s, parallel: parallel_config }]
            }
          },
          job_g: {
            script: 'echo job g',
            parallel: parallel_config,
            needs: {
              job: [
                {
                  name: job_name.to_s,
                  parallel: {
                    matrix: [
                      { PLATFORM: ["$PLATFORM"], STACK: ["$STACK"] },
                      { OS: ["$OS"], PROVIDER: ["$PROVIDER"] }
                    ]
                  }
                }
              ]
            }
          }
        }
      end

      it "'dependencies' with matrix variables should be expanded", :aggregate_failures do
        all_jobs = ["job_a: [centos, ruby]", "job_a: [centos, python]", "job_a: [centos, java]"]
        all_jobs.each do |job|
          expect(subject.dig(job.to_sym, :dependencies)).to match_array([job.gsub("job_a", "rspec")])
        end
      end

      it "'needs:job' with matrix variables should be expanded", :aggregate_failures do
        all_jobs = ["job_b: [centos, ruby]", "job_b: [centos, python]", "job_b: [centos, java]"]
        all_jobs.each do |job|
          expect(subject.dig(job.to_sym, :needs, :job)).to match_array([{ name: job.gsub("job_b", "rspec") }])
        end
      end

      it "'needs:parallel:matrix' with matrix variables should be expanded", :aggregate_failures do
        all_jobs = ["job_c: [centos, ruby]", "job_c: [centos, python]", "job_c: [centos, java]"]
        all_jobs.each do |job|
          expect(subject.dig(job.to_sym, :needs, :job)).to match_array([{ name: job.gsub("job_c", "rspec") }])
        end
      end

      it "'dependencies' on parallelized job should include all the jobs", :aggregate_failures do
        dependent_jobs.each do |dependent_job|
          expect(subject.dig(:job_d, :dependencies)).to include(dependent_job)
        end
      end

      it "'needs:job' on parallelized job should include all the jobs", :aggregate_failures do
        dependent_jobs.each do |dependent_job|
          expect(subject.dig(:job_e, :needs, :job)).to include({ name: dependent_job })
        end
      end

      it "'needs:parallel:matrix' on parallelized job should include all the jobs", :aggregate_failures do
        dependent_jobs.each do |dependent_job|
          expect(subject.dig(:job_f, :needs, :job)).to include({ name: dependent_job })
        end
      end

      it "each parameterized job should have as many dependencies as needs:parallel:matrix entries",
        :aggregate_failures do
        all_jobs = [
          "job_g: [centos, ruby]",
          "job_g: [centos, python]",
          "job_g: [centos, java]",
          "job_g: [ubuntu, aws]",
          "job_g: [ubuntu, gcp]"
        ]
        all_jobs.each do |job|
          expect(subject.dig(job.to_sym, :needs, :job).length).to eq(parallel_config[:matrix].length)
        end
      end

      it "variables for mismatching jobs should stay unexpanded", :aggregate_failures do
        all_jobs = [
          {
            name: "job_g: [centos, ruby]",
            needs: [
              { name: "rspec: [centos, ruby]" },
              { name: "rspec: [$OS, $PROVIDER]" }
            ]
          },
          {
            name: "job_g: [centos, python]",
            needs: [
              { name: "rspec: [centos, python]" },
              { name: "rspec: [$OS, $PROVIDER]" }
            ]
          },
          {
            name: "job_g: [centos, java]",
            needs: [
              { name: "rspec: [centos, java]" },
              { name: "rspec: [$OS, $PROVIDER]" }
            ]
          },
          {
            name: "job_g: [ubuntu, aws]",
            needs: [
              { name: "rspec: [ubuntu, aws]" },
              { name: "rspec: [$PLATFORM, $STACK]" }
            ]
          },
          {
            name: "job_g: [ubuntu, gcp]",
            needs: [
              { name: "rspec: [ubuntu, gcp]" },
              { name: "rspec: [$PLATFORM, $STACK]" }
            ]
          }
        ]
        all_jobs.each do |job|
          expect(subject.dig(job[:name].to_sym, :needs, :job)).to match_array(job[:needs])
        end
      end
    end
  end
end
