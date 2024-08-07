# frozen_string_literal: true

module Support
  module Rake
    module TaskWithDuration
      def execute(...)
        start = Time.now
        super
      ensure
        DurationTracker.instance.report_duration(name, Time.now - start)
      end
    end
  end
end
