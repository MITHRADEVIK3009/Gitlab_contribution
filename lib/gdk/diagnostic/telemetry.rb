# frozen_string_literal: true

module GDK
  module Diagnostic
    class Telemetry < Base
      TITLE = 'Telemetry'

      def success?
        telemetry_enabled? || !team_member? || diagnostic_opt_out?
      end

      def detail
        return if success?

        <<~MESSAGE
          As GitLab team member, we kindly ask you to enable telemetry, which reports command durations and crashes back to the GDK maintainers, so we can improve GDK for all contributors.

          To enable telemetry, run:

            gdk telemetry

          To opt out of this suggestion, run:

            touch .cache/.no-telemetry-diagnostic
        MESSAGE
      end

      private

      def telemetry_enabled?
        GDK::Telemetry.telemetry_enabled?
      end

      def team_member?
        Shellout.new(%w[git config --get user.email], chdir: config.gdk_root).run
          .include?('@gitlab.com')
      end

      def diagnostic_opt_out?
        config.__cache_dir.join('.no-telemetry-diagnostic').exist?
      end
    end
  end
end
