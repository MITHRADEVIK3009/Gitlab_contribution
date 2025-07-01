# frozen_string_literal: true

require 'net/http'
require 'json'

module GDK
  module Command
    module Predictive
      class Rspec < BaseCommand
        TEST_MAPPING_FILE = 'tests.yml'
        KNAPSACK_REPORT_URL = 'https://gitlab-org.gitlab.io/gitlab/knapsack/report-master.json'

        def run(_ = [])
          if changed_files.empty?
            out.info 'No changes detected. No tests will be run.'
            return true
          end

          static_test_mapping = retrieve_static_test_mapping

          if static_test_mapping.empty?
            out.warn "No tests related to the following changes were found:\n#{changed_files}"
            return true
          end

          out.puts "Testing against\n#{static_test_mapping}\nbased on the changes detected in the following files:\n#{changed_files}"
          out.warn 'Warning: If you are running tests for the first time, the setup might take a while.'

          if confirm?
            out.puts 'Running predicted tests ...'
            out.puts run_predicted_tests
          end

          true
        end

        def changed_files
          @changed_files ||= "#{shellout('git diff --name-only', chdir: gitlab_dir)}\n" \
            "#{shellout('git diff origin/master...HEAD --name-only', chdir: gitlab_dir)}"
          .split("\n").uniq.join("\n")
        end

        def retrieve_static_test_mapping
          @static_test_mapping ||= shellout("bundle exec tff -f #{TEST_MAPPING_FILE} #{changed_files.split("\n").join(' ')}", chdir: gitlab_dir)
        end

        def confirm?
          if knapsack_report.empty?
            out.prompt("No knapsack report available. Running the tests might take a long time.\nAre you sure you want to continue? [y/N]").match?(/\Ay(?:es)*\z/i)
          else
            out.prompt(
              "The estimated runtime of the tests is: #{Utils.format_duration(estimated_runtime)}.\nAre you sure you want to continue? [y/N]"
            ).match?(/\Ay(?:es)*\z/i)
          end
        end

        def run_predicted_tests
          Shellout.new(
            "bundle exec rspec #{retrieve_static_test_mapping.split("\n").join(' ')}",
            chdir: gitlab_dir
          ).stream
        end

        def estimated_runtime
          retrieve_static_test_mapping.split("\n").sum do |spec_path|
            # Missing specs default to 0.0 runtime for estimation
            knapsack_report[spec_path].to_f
          end
        end

        def knapsack_report
          @knapsack_report ||= begin
            JSON.parse(Net::HTTP.get(URI(KNAPSACK_REPORT_URL)))
          rescue StandardError => e
            out.warn "Failed to fetch knapsack report: #{e.message}"
            {}
          end
        end

        def gitlab_dir
          @gitlab_dir ||= config.gitlab.dir
        end

        def shellout(cmd, **args)
          Shellout.new(cmd, **args).run
        rescue StandardError => e
          out.abort("Failed to execute shell command: #{e.message}", report_error: true)
        end
      end
    end
  end
end
