# frozen_string_literal: true

module Gitlab
  module Ci
    class Config
      class Normalizer
        class NumberStrategy
          class << self
            def applies_to?(config)
              config.is_a?(Integer) || (config.is_a?(Hash) && config.key?(:number))
            end

            def build_from(job_name, display_name, config)
              total = config.is_a?(Hash) ? config[:number] : config

              Array.new(total) do |index|
                new(job_name, display_name, index.next, total)
              end
            end
          end

          def initialize(job_name, display_name, instance, total)
            @job_name = job_name
            @display_name = display_name
            @instance = instance
            @total = total
          end

          def attributes
            {
              name: name,
              instance: instance,
              parallel: { total: total }
            }.merge(display_name_parallel ? { display_name: display_name_parallel } : {})
          end

          def name
            "#{job_name} #{instance}/#{total}"
          end

          def display_name_parallel
            "#{display_name} #{instance}/#{total}" if display_name
          end

          private

          attr_reader :job_name, :display_name, :instance, :total
        end
      end
    end
  end
end
