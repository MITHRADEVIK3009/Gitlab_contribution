# frozen_string_literal: true

module Support
  module Rake
    module TaskWithTelemetry
      def execute(...)
        @telemetry_start = Process.clock_gettime(Process::CLOCK_MONOTONIC)

        begin
          super
          send_telemetry!(success: true)
        rescue StandardError
          send_telemetry!(success: false)
          raise
        end
      end

      private

      def telemetry_name
        "rake #{name}"
      end

      def send_telemetry!(success:)
        return unless GDK::Telemetry.telemetry_enabled?

        duration = Process.clock_gettime(Process::CLOCK_MONOTONIC) - @telemetry_start
        GDK::Telemetry.send_telemetry(success, telemetry_name, { duration: duration, environment: GDK::Telemetry.environment, platform: GDK::Machine.platform, architecture: GDK::Machine.architecture })
        GDK::Telemetry.flush_events
      end
    end
  end
end
