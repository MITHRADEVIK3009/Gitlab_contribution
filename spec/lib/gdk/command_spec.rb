# frozen_string_literal: true

RSpec.describe GDK::Command do
  commands = described_class::COMMANDS

  context 'with declared available command classes' do
    commands.each_value do |command_class_proc|
      it "expects #{command_class_proc.call} to inherit from GDK::Command::BaseCommand directly or indirectly" do
        command_class = command_class_proc.call

        expect(command_class < GDK::Command::BaseCommand).to be_truthy
      end
    end
  end

  describe '.run' do
    real_commands = commands.select { |_key, block| block.call.name }
    validating_config = real_commands.values.map(&:call).select(&:validate_config?)

    describe 'command invocation' do
      real_commands.each do |command, command_class_proc|
        command_klass = command_class_proc.call

        context "when invoking 'gdk #{command}' from command-line" do
          let(:argv) { [command] }

          it "delegates execution to #{command_klass}" do
            if validating_config.include?(command_klass)
              expect(described_class).to receive(:validate_config!).and_call_original
            else
              expect(described_class).not_to receive(:validate_config!)
            end

            expect_any_instance_of(command_klass).to receive(:run).and_return(true)

            expect { described_class.run(argv) }.to raise_error(SystemExit)
          end
        end
      end
    end

    context 'with an invalid command' do
      let(:command) { 'rstart' }

      it 'shows a helpful error message' do
        argv = [command]

        expect_output(:warn, message: "rstart is not a GDK command, did you mean - 'gdk restart' or 'gdk start'?")
        expect_output(:puts)
        expect_output(:info, message: "See 'gdk help' for more detail.")

        expect(described_class.run(argv)).to be_falsey
      end
    end
  end

  describe '.validate_config!' do
    let(:raw_yaml) { nil }

    before do
      GDK.instance_variable_set(:@config, nil)
      stub_raw_gdk_yaml(raw_yaml)
    end

    after do
      GDK.instance_variable_set(:@config, nil)
    end

    context 'with valid YAML', :hide_output do
      let(:raw_yaml) { "---\ngdk:\n  debug: true" }

      it 'returns nil' do
        expect(described_class.validate_config!).to be_nil
      end
    end

    shared_examples 'invalid YAML' do |error_message|
      it 'prints an error' do
        expect(GDK::Output).to receive(:error).with("Your GDK configuration is invalid.\n\n", StandardError)
        expect(GDK::Output).to receive(:puts).with(error_message, stderr: true)

        expect { described_class.validate_config! }.to raise_error(SystemExit).and output("\n").to_stderr
      end
    end

    context 'with invalid YAML' do
      let(:raw_yaml) { "---\ngdk:\n  debug" }

      # Ruby 3.3 warns with 'an instance of String'
      # Ruby 3.4 warns with 'fetch'
      it_behaves_like 'invalid YAML', /undefined method (`|')fetch' for ("debug":String|an instance of String)/
    end

    context 'with partially invalid YAML' do
      let(:raw_yaml) { "---\ngdk:\n  debug: fals" }

      it_behaves_like 'invalid YAML', "Value 'fals' for setting 'gdk.debug' is not a valid bool."
    end
  end

  describe '.check_workspace_setup_complete', :hide_output do
    let(:argv) { ['help'] }
    let(:in_workspace) { false }
    let(:setup_finished) { false }
    let(:cache_setup_complete) { GDK.config.__cache_dir.join('.gdk_setup_complete') }
    let(:help_text) { "Help! I need somebody! Help!\n" }

    subject(:run) do
      expect { described_class.run(argv) }.to raise_error(SystemExit)
    end

    before do
      stub_env('GL_WORKSPACE_DOMAIN_TEMPLATE', in_workspace ? '1' : nil)

      File.write(GDK.root.join('HELP'), help_text)
      allow(FileTest).to receive(:exist?).with(cache_setup_complete.to_s).and_return(setup_finished)
    end

    it 'does not warn anything' do
      expect(GDK::Output).to receive(:puts).with(help_text)
      expect(GDK::Output).not_to receive(:warn).with('GDK setup in progress...')

      run
    end

    context 'when in Workspace' do
      let(:in_workspace) { true }

      it 'warns about setup in progress' do
        expect(GDK::Output).to receive(:puts).with(help_text)
        expect(GDK::Output).to receive(:warn).with('GDK setup in progress...')
        expect(GDK::Output).to receive(:puts).with('Run `tail -f /projects/workspace-logs/poststart-stdout.log` to watch the progress.')

        run
      end

      context 'when command errors' do
        before do
          help = instance_double(GDK::Command::Help)

          allow(help).to receive(:run).and_raise(GDK::UserInteractionRequired, '')
          allow(GDK::Command::Help).to receive(:new).and_return(help)
        end

        it 'still warnings about setup in progress' do
          expect(GDK::Output).not_to receive(:puts).with(help_text)
          expect(GDK::Output).to receive(:warn).with('GDK setup in progress...')

          run
        end
      end

      context 'when setup finished' do
        let(:setup_finished) { true }

        it 'does not warn anything' do
          expect(GDK::Output).to receive(:puts).with(help_text)
          expect(GDK::Output).not_to receive(:warn).with('GDK setup in progress...')

          run
        end
      end

      context 'when running config command' do
        let(:argv) { ['config'] }

        it 'does not warn about setup in progress' do
          expect(GDK::Output).not_to receive(:warn).with('GDK setup in progress...')
          expect(GDK::Output).not_to receive(:puts).with('Run `tail -f /projects/workspace-logs/poststart-stdout.log` to watch the progress.')

          run
        end
      end
    end
  end

  private

  def expect_output(level, message: nil)
    expect(GDK::Output).to receive(level).with(message || no_args)
  end
end
