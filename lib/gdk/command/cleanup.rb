# frozen_string_literal: true

require 'rake'

module GDK
  module Command
    class Cleanup < BaseCommand
      def run(_ = [])
        return true unless continue?

        execute
      end

      private

      def continue?
        GDK::Output.warn('About to perform the following actions:')
        GDK::Output.puts(stderr: true)
        GDK::Output.puts('- Truncate gitlab/log/* files', stderr: true)
        GDK::Output.puts("- Truncate #{GDK::Services::GitlabHttpRouter::LOG_PATH} file", stderr: true)

        if unnecessary_installed_versions_of_software.any?
          GDK::Output.puts(stderr: true)
          GDK::Output.puts('- Uninstall any asdf software that is not defined in .tool-versions:', stderr: true)
          unnecessary_installed_versions_of_software.each do |name, versions|
            GDK::Output.puts("#{name} #{versions.keys.join(' ')}")
          end

          GDK::Output.puts(stderr: true)
          GDK::Output.puts('Run `GDK_CLEANUP_SOFTWARE=false gdk cleanup` to skip uninstalling software.')
        end

        GDK::Output.puts(stderr: true)

        return true if ENV.fetch('GDK_CLEANUP_CONFIRM', 'false') == 'true' || !GDK::Output.interactive?

        result = GDK::Output.prompt('Are you sure? [y/N]').match?(/\Ay(?:es)*\z/i)
        GDK::Output.puts(stderr: true)

        result
      end

      def delete_software?
        ENV.fetch('GDK_CLEANUP_SOFTWARE', 'true') == 'true'
      end

      def execute
        truncate_log_files
        truncate_http_router_log_files
        uninstall_unnecessary_software
      rescue StandardError => e
        GDK::Output.error(e)
        false
      end

      def truncate_log_files
        run_rake('gitlab:truncate_logs', 'false')
      end

      def truncate_http_router_log_files
        run_rake('gitlab:truncate_http_router_logs', 'false')
      end

      def unnecessary_installed_versions_of_software
        return [] unless delete_software?

        @unnecessary_installed_versions_of_software ||=
          Asdf::ToolVersions.new.unnecessary_installed_versions_of_software.sort_by { |name, _| name }
      end

      def uninstall_unnecessary_software
        return true if unnecessary_installed_versions_of_software.empty?

        run_rake('asdf:uninstall_unnecessary_software', 'false')
      end
    end
  end
end
