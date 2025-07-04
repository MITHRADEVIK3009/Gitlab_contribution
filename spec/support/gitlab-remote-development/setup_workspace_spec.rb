# frozen_string_literal: true

require_relative '../../../support/gitlab-remote-development/setup_workspace'

RSpec.describe SetupWorkspace do
  include ShelloutHelper

  let(:hostname) { 'test-hostname' }
  let(:ip_address) { '10.1.2.3' }
  let(:port) { 3000 }

  let(:success) { true }
  let(:duration) { 10 }
  let(:username) { SecureRandom.hex }
  let(:prompt_message) { GDK::Telemetry::PROMPT_TEXT }
  let(:telemetry_enabled) { true }
  let(:bootstrap_pid) { SecureRandom.random_number(1000).to_i }

  let(:workspace) { described_class.new }

  before do
    stub_const('GDK::Config::FILE', temp_path.join('gdk.yml'))
    stub_persisted_gdk_yaml({ 'telemetry' => { 'enabled' => telemetry_enabled } })
    stub_save_config

    stub_env('SERVICE_PORT_GDK', port)
    stub_env('GL_WORKSPACE_DOMAIN_TEMPLATE', '${PORT}.test.dev')
    allow(Socket).to receive_messages(gethostname: hostname, ip_address_list: [Addrinfo.ip(ip_address)])
    allow(Process).to receive(:clock_gettime).and_return(0, duration)

    allow(SecureRandom).to receive(:hex).and_return(username)

    stub_prompt('y', prompt_message)

    allow(GDK::Telemetry).to receive(:update_settings).and_call_original
    allow(GDK::Telemetry).to receive(:send_telemetry)
    stub_copy_initial_config
  end

  describe '#run', :hide_output do
    context "when we're not in a GitLab Workspace context" do
      it "doesn't run" do
        stub_gitlab_workspace_context(false)

        expect(GDK::Output).to receive(:info).with(%(Nothing to do as we're not a GitLab Workspace.\n\n))
        expect(Process).not_to receive(:spawn)
        expect(GDK.config).not_to receive(:save_yaml!)
        expect(FileUtils).not_to receive(:cp)
        workspace.run
      end
    end

    context 'when we are in a GitLab Workspace context' do
      before do
        stub_gitlab_workspace_context(true)
        stub_bootstrap_script(success)
      end

      context 'when GDK setup flag file does not exist' do
        before do
          allow(File).to receive(:exist?).and_call_original
          allow(File).to receive(:exist?).with(SetupWorkspace::GDK_SETUP_FLAG_FILE).and_return(false)
          allow(FileUtils).to receive(:mkdir_p)
          allow(FileUtils).to receive(:touch)
        end

        it 'executes the bootstrap script and creates GDK setup flag file' do
          expect(FileUtils).to receive(:touch).with(SetupWorkspace::GDK_SETUP_FLAG_FILE)

          workspace.run
        end

        it 'copies the default config from the image' do
          expect(FileUtils).to receive(:cp).with(File.join(SetupWorkspace::BOOTSTRAPPED_GDK_DIR, 'gdk.yml'), SetupWorkspace::ROOT_DIR)
          workspace.run
        end

        it 'saves the new configuration and the telemetry configuration' do
          expect(GDK.config).to receive(:save_yaml!).twice

          workspace.run
        end

        context 'when GITLAB_ACTIVATION_CODE is present' do
          it 'loads the license' do
            stub_env('GITLAB_ACTIVATION_CODE', 'test')
            stub_rake_tasks('gitlab:license:load[verbose]', success: true, display_output: true)
            workspace.run

            expect(GDK::Output).to have_received(:success).with('License Activation Code set up.')
          end

          it 'raises GDK::UserInteractionRequired if the license is invalid' do
            stub_env('GITLAB_ACTIVATION_CODE', 'invalid_test')
            stub_rake_tasks('gitlab:license:load[verbose]', success: false, display_output: true)
            expect { workspace.run }.to raise_error(GDK::UserInteractionRequired, 'Please add your Premium / Ultimate license manually')
          end
        end

        context 'when the bootstrap script fails' do
          let(:success) { false }

          it 'does not create GDK setup flag file' do
            expect(FileUtils).not_to receive(:touch).with(SetupWorkspace::GDK_SETUP_FLAG_FILE)

            workspace.run
          end
        end

        context 'when telemetry is enabled' do
          it 'sends telemetry' do
            expect(GDK::Telemetry).to receive(:update_settings).with('y')
            expect(workspace).to receive(:send_telemetry).with(success, duration)

            workspace.run
          end
        end

        context 'when telemetry is not enabled' do
          let(:telemetry_enabled) { false }

          before do
            stub_prompt('n', prompt_message)
            allow(GDK::Telemetry).to receive(:team_member?).and_return(team_member)
            allow(GDK::Telemetry).to receive(:update_settings).with('n')
          end

          context 'as team member' do
            let(:team_member) { true }

            it 'allows telemetry and sends event' do
              expect(GDK::Telemetry).to receive(:update_settings).with('y')
              expect(workspace).to receive(:send_telemetry).with(success, duration)

              workspace.run
            end
          end

          context 'as non-team member' do
            let(:team_member) { false }

            it 'does not allow telemetry and does not send event' do
              expect(GDK::Telemetry).to receive(:update_settings).with('n')
              expect(workspace).not_to receive(:send_telemetry)

              workspace.run
            end
          end
        end

        context 'when GDK_CONFIG is set' do
          shared_examples 'environment configuration' do |format|
            let(:wrong_type_config) do
              {
                'runner' => {
                  'enabled' => 'abc'
                }
              }
            end

            let(:good_config) do
              {
                'runner' => {
                  'enabled' => true
                }
              }
            end

            let(:webpack_and_vite_enabled) do
              {
                'webpack' => {
                  'enabled' => true
                },
                'vite' => {
                  'enabled' => true
                }
              }
            end

            it 'does gracefully handle type errors' do
              stub_env('GDK_CONFIG', format.dump(wrong_type_config))
              expect { workspace.run }.not_to raise_error
              expect(GDK.config.runner.enabled).to be(false)
              expect(GDK::Output).to have_received(:warn).with(/for setting 'runner.enabled' is not a valid bool/)
            end

            it 'does gracefully handle syntax errors' do
              stub_env('GDK_CONFIG', '[')
              expect { workspace.run }.not_to raise_error
              expect(GDK::Output).to have_received(:warn).with(/Expected JSON or YAML/)
            end

            it 'does gracefully handle service configuration issues' do
              stub_env('GDK_CONFIG', format.dump(webpack_and_vite_enabled))
              expect { workspace.run }.not_to change { GDK.config.webpack.enabled? }
              expect(GDK::Output).to have_received(:warn).with(/Running vite and webpack at the same time is unsupported/)
            end

            it 'does merge configurations' do
              stub_env('GDK_CONFIG', format.dump(good_config))
              expect { workspace.run }.not_to raise_error
              expect(GDK.config.runner.enabled).to be(true)
            end
          end

          context 'when additional GDK_CONFIG is provided as JSON' do
            it_behaves_like 'environment configuration', JSON
          end

          context 'when additional GDK_CONFIG is provided as YAML' do
            it_behaves_like 'environment configuration', YAML
          end
        end
      end

      context 'when GDK setup flag file exists' do
        before do
          allow(File).to receive(:exist?).with(SetupWorkspace::GDK_SETUP_FLAG_FILE).and_return(true)
        end

        it 'does not execute the bootstrap script and outputs information about GDK is already being bootstrapped' do
          expect(workspace).not_to receive(:execute_bootstrap)
          expect(GDK::Output).to receive(:info).with("#{SetupWorkspace::GDK_SETUP_FLAG_FILE} exists, GDK has already been bootstrapped.\n\nRemove the #{SetupWorkspace::GDK_SETUP_FLAG_FILE} to re-bootstrap.")

          workspace.run
        end

        it 'does not copy the initial config from the image' do
          expect(FileUtils).not_to receive(:cp).with(File.join(SetupWorkspace::BOOTSTRAPPED_GDK_DIR, 'gdk.yml'), SetupWorkspace::ROOT_DIR)
          workspace.run
        end
      end
    end
  end

  def stub_gitlab_workspace_context(is_a_gitlab_workspace)
    allow(ENV).to receive(:key?).and_call_original
    allow(ENV).to receive(:key?).with('GL_WORKSPACE_DOMAIN_TEMPLATE').and_return(is_a_gitlab_workspace)

    allow(Dir).to receive(:exist?).and_call_original
    allow(Dir).to receive(:exist?).with(described_class::ROOT_DIR).and_return(is_a_gitlab_workspace)
  end

  def stub_bootstrap_script(success)
    status = instance_double(Process::Status, success?: success)
    allow(Process).to receive(:spawn).and_return(bootstrap_pid)
    allow(Process::Status).to receive(:wait).with(bootstrap_pid).and_return(status)
  end

  def stub_save_config
    allow(GDK.config).to receive(:save_yaml!)
  end

  def stub_copy_initial_config(raise: false)
    cp_mock = allow(FileUtils).to receive(:cp).with(File.join(SetupWorkspace::BOOTSTRAPPED_GDK_DIR, 'gdk.yml'), SetupWorkspace::ROOT_DIR)
    return unless raise

    cp_mock.and_raise(StandardError)
  end
end
