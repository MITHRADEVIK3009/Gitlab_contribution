# frozen_string_literal: true

module GDK
  module Command
    module Predictive
      class Jest < BaseCommand
        def run(_ = [])
          if changed_js_files.empty?
            out.info 'No changes were detected in JavaScript files. Nothing to do.'
            return true
          end

          out.info "Detected changes in JavaScript files:\n#{changed_js_files}"
          download_and_extract_fixtures
          run_jest_related_tests

          true
        end

        def changed_js_files
          @changed_js_files ||= "#{shellout('git diff --name-only -z', chdir: gitlab_dir)}\n" \
            "#{shellout('git diff origin/master...HEAD --name-only -z', chdir: gitlab_dir)}"
          .split("\0")
          .select { |file| file.end_with?('.js', '.cjs', '.mjs', '.vue', '.graphql') }
          .uniq
        end

        def download_and_extract_fixtures
          Shellout.new(
            'scripts/frontend/download_fixtures.sh --branch master',
            chdir: gitlab_dir
          ).stream
        end

        def run_jest_related_tests
          cmd = Utils.prefix_command(
            "bundle", "exec", "yarn", "jest",
            "--passWithNoTests", "--findRelatedTests",
            *changed_js_files)

          Shellout.new(*cmd, chdir: gitlab_dir).stream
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
