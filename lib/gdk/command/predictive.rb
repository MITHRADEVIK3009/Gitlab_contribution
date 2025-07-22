# frozen_string_literal: true

module GDK
  module Command
    class Predictive < BaseCommand
      def run(args = [])
        begin
          GDK::Predictive::Rspec.new.execute(force: args.include?('--yes')) if args.empty? || args.include?('--rspec')
        rescue StandardError => e
          out.error("RSpec test execution failed: #{e.message}", e, report_error: true)
        end

        begin
          GDK::Predictive::Jest.new.execute if args.empty? || args.include?('--jest')
        rescue StandardError => e
          out.error("Jest test execution failed: #{e.message}", e, report_error: true)
        end

        true
      end
    end
  end
end
