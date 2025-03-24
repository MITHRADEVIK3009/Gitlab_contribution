# frozen_string_literal: true

RSpec.describe 'rake gdk:migrate' do
  before(:all) do
    Rake.application.rake_require('tasks/gdk')
  end

  it 'invokes its dependencies' do
    expect(task.prerequisites).to eq(%w[
      migrate:anonymize_telemetry_username
    ])
  end
end

RSpec.describe 'rake gdk:migrate:anonymize_telemetry_username' do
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

    allow(GDK.config).to receive(:save_yaml!)
  end

  shared_examples 'migrates to anonymous ID' do
    it 'replaces the username with an anonymous ID' do
      expect { task.invoke }.to output(/Telemetry username has been anonymized./).to_stdout
      expect(GDK.config.telemetry.username).not_to eq(username)
      expect(GDK.config.telemetry.username).to match(/^\h{32}$/)
    end
  end

  context 'when telemetry is enabled' do
    let(:enabled) { true }

    it_behaves_like 'migrates to anonymous ID'

    context 'with empty username' do
      let(:username) { '' }

      it_behaves_like 'migrates to anonymous ID'
    end

    context 'with already anonymous ID' do
      let(:username) { SecureRandom.hex }

      it 'does not change the username' do
        expect { task.invoke }.not_to output.to_stdout
        expect(GDK.config.telemetry.username).to eq(username)
      end
    end
  end

  context 'when telemetry is disabled' do
    let(:enabled) { false }

    it 'does not change the username' do
      expect { task.invoke }.not_to output.to_stdout
      expect(GDK.config.telemetry.username).to eq(username)
    end
  end
end
