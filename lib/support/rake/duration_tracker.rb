# frozen_string_literal: true

module Support
  module Rake
    class DurationTracker
      DurationInfo = Struct.new('Duration', :name, :seconds, keyword_init: true)
      DIVIDER = "-" * 80

      def self.instance
        @instance ||= DurationTracker.new
      end

      def initialize
        @durations = []
        @mutex = Mutex.new
      end

      def report_start
        @start ||= Time.now
      end

      def report_duration(name, seconds)
        @mutex.synchronize do
          @durations.push(DurationInfo.new(name: name, seconds: seconds))
        end
      end

      def print_report!(verb: "updated")
        @mutex.synchronize do
          next if @durations.empty?
          next if @start.nil?

          puts
          puts DIVIDER
          puts "#{verb.capitalize} successfully!"
          puts

          @durations.each do |info|
            duration = info.seconds.round(3)
            duration = "<0.01" if duration < 0.01

            puts "#{info.name}: #{duration}s"
          end

          total_duration = Time.now - @start
          puts
          puts "Took #{total_duration.round(2)} second#{'s' if total_duration != 1}"
          puts DIVIDER

          @durations = []
        end
      end
    end
  end
end
