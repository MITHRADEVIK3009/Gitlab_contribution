# frozen_string_literal: true

module Gitlab
  module Ci
    class Config
      class Normalizer
        include Gitlab::Utils::StrongMemoize

        def initialize(jobs_config)
          @jobs_config = jobs_config
        end

        def normalize_jobs
          return {} unless @jobs_config
          return @jobs_config if parallelized_jobs.empty?

          expand_parallelize_jobs do |job_name, config, matrix_variables|
            if config[:dependencies]
              config[:dependencies] = expand_names(config[:dependencies], matrix_variables)
            end

            if job_needs = config.dig(:needs, :job)
              config[:needs][:job] = expand_needs(job_needs, matrix_variables)
            end

            config
          end
        end

        private

        def expand_names(job_names, variables)
          return unless job_names

          job_names.flat_map do |job_name|
            if FeatureFlags.enabled?(:expand_matrix_variables_in_dependencies_and_needs, type: :beta)
              (parallelized_jobs[job_name.to_sym]&.map(&:name) || [job_name]).map do |name|
                ExpandVariables.expand_existing(name, -> { variables })
              end
            else
              parallelized_jobs[job_name.to_sym]&.map(&:name) || job_name
            end
          end
        end

        def expand_needs(job_needs, variables)
          return unless job_needs

          job_needs.flat_map do |job_need|
            job_need_name = job_need[:name].to_sym

            if FeatureFlags.enabled?(:expand_matrix_variables_in_dependencies_and_needs, type: :beta)
              if all_jobs = parallelized_jobs[job_need_name]
                if job_need.key?(:parallel)
                  all_jobs = parallelize_job_config(job_need_name, job_need.delete(:parallel))
                end

                all_jobs.map do |job|
                  job_need.merge(name: ExpandVariables.expand_existing(job.name, -> { variables }))
                end
              else
                job_need.merge(name: ExpandVariables.expand_existing(job_need[:name], -> { variables }))
              end
            else
              # rubocop:disable Style/IfInsideElse -- Wrap the feature flag disabled branch in 'else' block
              if all_jobs = parallelized_jobs[job_need_name]
                if job_need.key?(:parallel)
                  all_jobs = parallelize_job_config(job_need_name, job_need.delete(:parallel))
                end

                all_jobs.map { |job| job_need.merge(name: job.name) }
              else
                job_need
              end
              # rubocop:enable Style/IfInsideElse
            end
          end
        end

        def duplicate_job_config(config)
          job_config = config.dup

          if config.dig(:needs, :job)
            # Create a new instance of the needs:job hash for each
            # parallelized jobs.
            job_config[:needs] = config[:needs].deep_merge({ job: [] })
            config[:needs][:job].each do |need_job|
              job_config[:needs][:job] << need_job.dup
            end
          end

          job_config
        end

        def parallelized_jobs
          strong_memoize(:parallelized_jobs) do
            @jobs_config.each_with_object({}) do |(job_name, config), hash|
              next unless config[:parallel]

              hash[job_name] = parallelize_job_config(job_name, config[:parallel])
            end
          end
        end

        def expand_parallelize_jobs
          @jobs_config.each_with_object({}) do |(job_name, config), hash|
            if parallelized_jobs.key?(job_name)
              parallelized_jobs[job_name].each do |job|
                if FeatureFlags.enabled?(:expand_matrix_variables_in_dependencies_and_needs, type: :beta)
                  job_attributes = job.attributes
                  parallelized_job_config = duplicate_job_config(config.deep_merge(job_attributes))
                  if matrix_variables = job_attributes[:job_variables].dup
                    matrix_variables.stringify_keys!
                  end

                  hash[job.name.to_sym] = yield(job.name, parallelized_job_config, matrix_variables)
                else
                  hash[job.name.to_sym] = yield(job.name, config.deep_merge(job.attributes))
                end
              end
            else
              hash[job_name] = yield(job_name, config)
            end
          end
        end

        def parallelize_job_config(name, config)
          Normalizer::Factory.new(name, config).create
        end
      end
    end
  end
end
