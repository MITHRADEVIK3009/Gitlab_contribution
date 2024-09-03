# frozen_string_literal: true

module Support
  module Rake
    module TaskWithDuration
      def execute(...)
        DurationTracker.instance.report_start
        start = Time.now
        super
      ensure
        DurationTracker.instance.report_duration(name, Time.now - start) unless @skipped || actions.empty?
      end
    end
  end
end
