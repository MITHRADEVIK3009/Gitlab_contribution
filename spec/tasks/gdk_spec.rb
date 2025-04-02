# frozen_string_literal: true

RSpec.describe 'rake gdk:migrate' do
  before(:all) do
    Rake.application.rake_require('tasks/gdk')
  end

  it 'invokes its dependencies' do
    expect(task.prerequisites).to eq(%w[
      migrate:update_telemetry_settings
      migrate:mise
    ])
  end
end

RSpec.describe 'rake gdk:migrate:update_telemetry_settings' do
  let(:enabled) { false }
  let(:is_team_member) { false }
  let(:username) { 'telemetry_user' }

  before(:all) do
    Rake.application.rake_require('tasks/gdk')
  end

  before do
    stub_gdk_yaml(<<~YAML)
      telemetry:
        enabled: #{enabled}
        username: #{username.inspect}
    YAML

    allow(GDK::Telemetry).to receive(:team_member?).and_return(is_team_member)
    allow(GDK.config).to receive(:save_yaml!)
  end

  context 'when telemetry is disabled' do
    let(:enabled) { false }

    context 'and user is not a GitLab team member' do
      it 'does nothing' do
        expect(GDK::Telemetry).not_to receive(:update_settings)

        task.invoke
      end
    end

    context 'and user is a team member' do
      let(:is_team_member) { true }

      it 'enables telemetry' do
        expect(GDK::Telemetry).to receive(:update_settings).with('y')
        expect(GDK::Output).to receive(:info).with('Telemetry has been automatically enabled for you as a GitLab team member.')

        task.invoke
      end
    end
  end

  context 'when telemetry is enabled and username is not anonymized' do
    let(:enabled) { true }
    let(:generated_username) { SecureRandom.hex }

    before do
      allow(SecureRandom).to receive(:hex).and_return(generated_username)
    end

    it 'anonymizes the username' do
      expect { task.invoke }.to output(/Telemetry username has been anonymized./).to_stdout
      expect(GDK.config.telemetry.username).not_to eq(username)
      expect(GDK.config.telemetry.username).to match(/^\h{32}$/)
    end
  end
end
