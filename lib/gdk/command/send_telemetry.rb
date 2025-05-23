# frozen_string_literal: true

module GDK
  module Command
    class SendTelemetry < BaseCommand
      def run(args = [])
        metric = args[0]
        value = args[1]

        unless metric && value
          GDK::Output.puts 'Usage: gdk send-telemetry <metric> <value>'
          return false
        end

        GDK::Telemetry.send_custom_event(metric, value)
        GDK::Output.debug("Telemetry event sent: metric=#{metric}, value=#{value}")
        true
      end
    end
  end
end
