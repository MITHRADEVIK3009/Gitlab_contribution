# frozen_string_literal: true

module GDK
  module Command
    class Predictive < BaseCommand
      def run(args = [])
        success = true
        begin
          force = !!args.delete('--yes')
          GDK::Predictive::Rspec.new.execute(force: force) if args.empty? || args.include?('--rspec')
        rescue StandardError => e
          out.error("RSpec test execution failed: #{e.message}", e, report_error: true)
          success = false
        end

        begin
          GDK::Predictive::Jest.new.execute if args.empty? || args.include?('--jest')
        rescue StandardError => e
          out.error("Jest test execution failed: #{e.message}", e, report_error: true)
          success = false
        end

        success
      end
    end
  end
end
