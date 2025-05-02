# frozen_string_literal: true

module GDK
  module Diagnostic
    class Uptime < Base
      TITLE = 'Uptime'
      UPTIME_REGEX = /up\s+(\d+:\d+)/
      MAX_UPTIME_HOURS = 24

      def success?
        @success ||= uptime_hours.nil? || uptime_hours < MAX_UPTIME_HOURS
      end

      def detail
        return if success?

        <<~MESSAGE
          Your machine has been up for #{uptime_hours.floor} hours.

          We highly recommended that you reboot your machine if you are encountering
          issues with GDK and it has been up for more than #{MAX_UPTIME_HOURS} hours.
        MESSAGE
      end

      private

      def uptime_hours
        uptime = GDK::Shellout.new('uptime').run.match(UPTIME_REGEX)&.captures
        return nil unless uptime

        hours, minutes = uptime[0].split(':')

        ((hours.to_i * 60.0) + minutes.to_i) / 60.0
      end
    end
  end
end
