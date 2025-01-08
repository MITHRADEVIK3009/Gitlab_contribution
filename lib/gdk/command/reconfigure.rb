# frozen_string_literal: true

module GDK
  module Command
    # Handles `gdk reconfigure` command execution
    class Reconfigure < BaseCommand
      def run(_args = [])
        unless run_rake_gdk_config
          out.error("Failed to generate gdk.config.yml, check your gdk.yml.")
          false
        end

        # already done in `rake gdk-config.mk`
        ENV['SKIP_GENERATE_GDK_CONFIG_MK'] = '1'

        diff = diff_config
        success = run_rake_reconfigure

        if success
          out.success('Successfully reconfigured!')

          unless diff.empty?
            out.puts
            out.puts diff unless diff.empty?
          end
        else
          out.error('Failed to reconfigure.')
          display_help_message
        end

        success
      end

      private

      def diff_config
        Diagnostic::Configuration.new.config_diff
      end

      def run_rake_gdk_config
        Rake::Task['gdk-config.mk'].invoke(silent: true)
        true
      rescue RuntimeError => e
        out.error(e.message)
        false
      end

      def run_rake_reconfigure
        Rake::Task[:reconfigure].invoke
        true
      rescue RuntimeError => e
        out.error(e.message)
        false
      end
    end
  end
end
