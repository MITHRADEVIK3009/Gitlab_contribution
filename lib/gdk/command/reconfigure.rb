# frozen_string_literal: true

module GDK
  module Command
    # Handles `gdk reconfigure` command execution
    class Reconfigure < BaseCommand
      def run(_args = [])
        success = run_rake_reconfigure

        if success
          GDK::Output.success('Successfully reconfigured!')
        else
          GDK::Output.error('Failed to reconfigure.')
          display_help_message
        end

        success
      end

      def run_rake_reconfigure
        Rake::Task[:reconfigure].invoke
        true
      rescue RuntimeError => e
        GDK::Output.error(e.message)
        false
      end
    end
  end
end
