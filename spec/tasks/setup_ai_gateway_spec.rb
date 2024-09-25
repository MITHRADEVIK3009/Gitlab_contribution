# frozen_string_literal: true

RSpec.describe 'rake setup_ai_gateway', :hide_output do
  let(:env_file) { AI_GATEWAY_ENV_FILE }
  let(:env_runit_file) { ENV_RUNIT_FILE }
  let(:log_file) { LOG_FILE }
  let(:gateway_enabled) { false }
  let(:raw_yaml) { "---\ngitlab_ai_gateway:\n  enabled: #{gateway_enabled}\ngdk:\n  root: /path/to/gdk" }

  before(:all) do
    Rake.application.rake_require('tasks/setup_ai_gateway')
  end

  before do
    stub_raw_gdk_yaml(raw_yaml)
    allow(GDK::Output).to receive(:prompt).and_return('test_input')
    allow(File).to receive_messages(write: nil, exist?: false, read: '', open: nil)
    allow(GDK.config).to receive(:bury!).with('gitlab_ai_gateway.enabled', true)
    allow(GDK.config).to receive(:save_yaml!)
    allow_any_instance_of(GDK::Command::Update).to receive(:run)
    allow_any_instance_of(GDK::Command::Restart).to receive(:run)
  end

  context 'when running the task' do
    before do
      allow(GDK::Output).to receive(:prompt).with('Enter your Anthropic API key').and_return('test_api_key')
      allow(GDK::Output).to receive(:prompt)
        .with('Do you want to set additional environment variables for debugging? [y/N]')
        .and_return('y')
      allow(GDK::Output).to receive(:prompt)
        .with('Do you want to enable Duo Features in SaaS (GitLab.com) Mode? [y/N]')
        .and_return('y')
      allow(GDK::Output).to receive(:prompt)
        .with('Do you want to enable hot reload?[y/N]')
        .and_return('y')
      allow(File).to receive(:exist?).with(env_file.to_s).and_return(false)
    end

    it 'configures AI Gateway, updates environment, and restarts services' do
      expect(GDK.config).to receive(:bury!).with('gitlab_ai_gateway.enabled', true)
      expect(GDK.config).to receive(:save_yaml!)
      expect(File).to receive(:write).with(env_file.to_s, "ANTHROPIC_API_KEY=test_api_key\n").ordered
      expect(GDK).to receive(:make).with('gitlab-ai-gateway-gcloud-setup')
      expect(File).to receive(:write).with(env_file.to_s, "AIGW_LOGGING__LEVEL=debug\n")
      expect(File).to receive(:write).with(env_file.to_s, "AIGW_LOGGING__FORMAT_JSON=false\n")
      expect(File).to receive(:write).with(
        env_file.to_s,
        %r{AIGW_LOGGING__TO_FILE=.*/log/gitlab-ai-gateway/gateway_debug\.log\n}
      )
      expect(File).to receive(:write).with(env_file.to_s, "AIGW_FASTAPI__RELOAD=true\n")
      expect(File).to receive(:open).with(env_runit_file.to_s, 'a')

      task.execute
    end
  end

  context 'when user declines debug variables and hot reload' do
    let(:gateway_enabled) { true }

    before do
      allow(GDK::Output).to receive(:prompt).with('Enter your Anthropic API key').and_return('test_api_key')
      allow(GDK::Output).to receive(:prompt).with(/Do you want to set additional environment variables for debugging?/)
                                            .and_return('n')
      allow(GDK::Output).to receive(:prompt).with('Do you want to enable hot reload?[y/N]').and_return('n')
    end

    it 'skips setting debug variables and enabling hot reload' do
      expect(File).not_to receive(:write).with(env_file.to_s, /AIGW_LOGGING__LEVEL=debug/)
      expect(File).not_to receive(:write).with(env_file.to_s, /AIGW_FASTAPI__RELOAD=true/)

      task.execute
    end
  end

  context 'when export variables already exist' do
    let(:gateway_enabled) { true }

    let(:content) do
      "export GITLAB_SIMULATE_SAAS=#{simulate_saas ? '1' : '0'}"
    end

    before do
      allow(File).to receive(:exist?).with(env_runit_file.to_s).and_return(true)
    end

    context 'GITLAB_SIMULATE_SAAS exists' do
      before do
        allow(File).to receive(:read).with(env_runit_file.to_s).and_return(content)
        allow(GDK::Output).to receive(:prompt).with('Do you want to enable AI Gateway in Saas? [y/N]')
                                              .and_return(simulate_saas)
      end

      context 'simulated saas is enabled' do
        let(:simulate_saas) { true }

        it 'writes the AI_GATEWAY_URL export variable' do
          expect(File).to receive(:open).with(env_runit_file.to_s, 'a')

          task.execute
        end
      end

      context 'simulated saas is disabled' do
        let(:simulate_saas) { false }

        it 'writes the AI_GATEWAY_URL export variable' do
          expect(File).to receive(:open).with(env_runit_file.to_s, 'a')

          task.execute
        end
      end
    end

    context 'AI_GATEWAY_URL already exists' do
      before do
        allow(File).to receive(:read).with(env_runit_file.to_s).and_return('export AI_GATEWAY_URL=http://0.0.0.0:5052')
      end

      it 'updates env.runit file with GITLAB_SIMULATE_SAAS' do
        expect(File).to receive(:open).with(env_runit_file.to_s, 'a')

        task.execute
      end
    end

    context 'when env.runit file already set' do
      let(:gateway_enabled) { true }

      before do
        allow(File).to receive(:exist?).with(env_runit_file.to_s).and_return(true)
        allow(File).to receive(:read).with(env_runit_file.to_s).and_return("export GITLAB_SIMULATE_SAAS=1\n" \
          'export AI_GATEWAY_URL=http://0.0.0.0:5052')
      end

      it 'does not update env.runit file' do
        expect(File).not_to receive(:open).with(env_runit_file.to_s, 'a')

        task.execute
      end
    end
  end

  context 'when env.runit file does not exist' do
    let(:gateway_enabled) { true }

    before do
      allow(File).to receive(:exist?).with(env_runit_file.to_s).and_return(false)
    end

    it 'creates the file and adds GITLAB_SIMULATE_SAAS export' do
      expect(File).to receive(:open).with(env_runit_file.to_s, 'a')
      task.execute
    end
  end

  context 'when .env file already exists' do
    let(:existing_env_content) { "EXISTING_VAR=value\n" }
    let(:gateway_enabled) { true }

    before do
      allow(File).to receive(:exist?).with(env_file.to_s).and_return(true)
      allow(File).to receive(:read).with(env_file.to_s).and_return(existing_env_content)
      allow(GDK::Output).to receive(:prompt).with('Enter your Anthropic API key').and_return('test_api_key')
    end

    it 'updates existing ANTHROPIC_API_KEY if present' do
      allow(File).to receive(:read).with(env_file.to_s).and_return("ANTHROPIC_API_KEY=old_key\n")
      expect(File).to receive(:write).with(env_file.to_s, "ANTHROPIC_API_KEY=test_api_key\n")

      task.execute
    end

    it 'appends ANTHROPIC_API_KEY if not present' do
      expect(File).to receive(:write).with(env_file.to_s, "EXISTING_VAR=value\nANTHROPIC_API_KEY=test_api_key\n")

      task.execute
    end

    it 'handles frozen strings correctly' do
      frozen_content = "EXISTING_VAR=value\n"
      allow(File).to receive(:read).with(env_file.to_s).and_return(frozen_content)
      expect(File).to receive(:write).with(env_file.to_s, "EXISTING_VAR=value\nANTHROPIC_API_KEY=test_api_key\n")

      expect { task.execute }.not_to raise_error
    end
  end
end
