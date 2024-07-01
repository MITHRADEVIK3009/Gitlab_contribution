# frozen_string_literal: true

module GDK
  module Command
    class Evaluate < BaseCommand
      SUPPORTED_COMMANDS = {
        'chat' => 'evaluation_scripts/chat/evaluate.py',
        'code_suggestions' => 'evaluation_scripts/code_suggestions/evaluate.py'
      }.freeze

      def run(args = [])
        sub_command = args.pop
        command = SUPPORTED_COMMANDS[sub_command]
        unless command
          GDK::Output.warn("Supported sub-commands are - #{SUPPORTED_COMMANDS.keys.join(', ')}")
          return false
        end

        unless project_exists?
          GDK::Output.warn('The ELI5 project has not yet been setup. Please see doc/howto/eli5.md.')
          return false
        end

        dataset_name = prompt_dataset_name(sub_command)
        return false if dataset_name.empty?

        sh = Shellout.new("poetry run python #{command} --dataset #{dataset_name}", chdir: project_path.to_s)
        sh.execute

        sh.success?
      end

      private

      def project_exists?
        File.exist?(project_path.join('README.md').to_s)
      end

      def project_path
        @project_path ||= config.gdk_root.join('gitlab-eli5')
      end

      def prompt_dataset_name(sub_command)
        GDK::Output.prompt("Enter the dataset name for '#{sub_command}'")
      end
    end
  end
end
