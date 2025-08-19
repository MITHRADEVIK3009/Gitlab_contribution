# frozen_string_literal: true

require 'spec_helper'

RSpec.describe GDK::ToolVersionsUpdater do
  subject(:updater) { described_class.new }

  describe '.enabled_services' do
    subject(:enabled_services) { described_class.enabled_services }

    it { is_expected.to include('rails-web') }

    it 'returns a dup each time' do
      expect(enabled_services.object_id).not_to eq(described_class.enabled_services.object_id)
    end
  end

  describe '#run' do
    let(:gitlab_branch) { 'master' }
    let(:gitlab_shell_version) { 'v1.0.0' }
    let(:gitaly_version) { 'a' * 40 }
    let(:gitlab_url) { "https://gitlab.com/gitlab-org/gitlab/-/raw/#{gitlab_branch}/.tool-versions" }
    let(:gitlab_shell_url) { "https://gitlab.com/gitlab-org/gitlab-shell/-/raw/#{gitlab_shell_version}/.tool-versions" }
    let(:gitaly_url) { "https://gitlab.com/gitlab-org/gitaly/-/raw/#{gitaly_version}/.tool-versions" }

    before do
      allow(GDK.config).to receive_message_chain(:gitlab, :default_branch).and_return(gitlab_branch)
      allow(GDK.config).to receive_message_chain(:gitlab_shell, :__version).and_return(gitlab_shell_version)
      allow(GDK.config).to receive_message_chain(:gitaly, :__version).and_return(gitaly_version)

      allow(described_class).to receive(:enabled_services).and_return(%w[gitaly])

      allow(updater).to receive(:git_fetch_version_files)
      allow(updater).to receive(:install_tools)
      allow(updater).to receive(:cleanup)

      allow(updater).to receive(:http_get).with(gitlab_url).and_return("nodejs 22.12.0\nruby 3.3.7 3.2.4\nrust 1.73.0")
      allow(updater).to receive(:http_get).with(gitlab_shell_url).and_return("ruby 3.3.0\ngolang 1.24.1")
      allow(updater).to receive(:http_get).with(gitaly_url).and_return("# Tool versions used by Gitaly\ngolang 1.23.6\nruby 3.3.7")

      allow(updater).to receive(:root_tool_versions).and_return([
        ['markdownlint-cli2', '0.17.1'],
        ['vale', '3.9.3']
      ])

      allow(GDK::Output).to receive(:info)
      allow(GDK::Output).to receive(:debug)
      allow(GDK::Output).to receive(:success)
    end

    context 'when mise is enabled' do
      before do
        allow(GDK).to receive_message_chain(:config, :mise, :enabled?).and_return(true)
        allow(GDK).to receive_message_chain(:config, :asdf, :opt_out?).and_return(true)
        allow(GDK::Dependencies).to receive(:mise_available?).and_return(true)
        allow(updater).to receive(:expected_mise_version).and_return('2025.8.4')
      end

      it 'writes correct tool versions to combined file and sets mise env vars' do
        expected_content = <<~CONTENT
          golang 1.23.6 1.24.1
          ruby 3.3.7 3.2.4 3.3.0
          nodejs 22.12.0
          rust 1.73.0
          markdownlint-cli2 0.17.1
          vale 3.9.3
        CONTENT

        expect(File).to receive(:write).with(described_class::COMBINED_TOOL_VERSIONS_FILE, expected_content)

        updater.run

        expect(ENV.fetch('MISE_OVERRIDE_TOOL_VERSIONS_FILENAMES')).to eq(described_class::COMBINED_TOOL_VERSIONS_FILE)
        expect(ENV.fetch('MISE_RUST_VERSION')).to eq('1.73.0')
        expect(ENV.fetch('RUST_WITHOUT')).to eq('rust-docs')
      end

      context 'when mise is at expected version' do
        before do
          stub_mise_version("{\"version\":\"2025.8.8 macos-arm64 (2025-08-11)\"}")
        end

        it 'skips mise update' do
          expect(GDK::Shellout).not_to receive(:new).with(%w[mise self-update -y])

          updater.run
        end
      end

      context 'when mise needs update' do
        before do
          stub_mise_version("{\"version\":\"2025.6.8 macos-arm64 (2025-06-11)\"}")
        end

        it 'updates mise using self-update' do
          update_shellout = instance_double(GDK::Shellout)
          allow(update_shellout).to receive_messages(execute: update_shellout, success?: true)

          expect(GDK::Shellout).to receive(:new).with(%w[mise self-update -y]).and_return(update_shellout)
          updater.run
        end

        context 'when self-update fails on macOS' do
          before do
            allow(GDK::Machine).to receive_messages(macos?: true, linux?: false)
          end

          it 'falls back to brew update' do
            self_update_shellout = instance_double(GDK::Shellout)
            brew_update_shellout = instance_double(GDK::Shellout)

            allow(self_update_shellout).to receive_messages(execute: self_update_shellout, success?: false)
            allow(brew_update_shellout).to receive_messages(execute: brew_update_shellout, success?: true)

            expect(GDK::Shellout).to receive(:new).with(%w[mise self-update -y]).and_return(self_update_shellout)
            expect(GDK::Shellout).to receive(:new).with('brew update && brew upgrade mise').and_return(brew_update_shellout)

            updater.run
          end
        end

        context 'when self-update fails on Linux' do
          before do
            allow(GDK::Machine).to receive_messages(macos?: false, linux?: true)
          end

          it 'falls back to apt update' do
            self_update_shellout = instance_double(GDK::Shellout)
            apt_update_shellout = instance_double(GDK::Shellout)

            allow(self_update_shellout).to receive_messages(execute: self_update_shellout, success?: false)
            allow(apt_update_shellout).to receive_messages(execute: apt_update_shellout, success?: true)

            expect(GDK::Shellout).to receive(:new).with(%w[mise self-update -y]).and_return(self_update_shellout)
            expect(GDK::Shellout).to receive(:new).with('apt update && apt upgrade mise').and_return(apt_update_shellout)

            updater.run
          end
        end

        context 'when all update methods fail' do
          it 'logs unsuccessful update message' do
            self_update_shellout = instance_double(GDK::Shellout)
            system_update_shellout = instance_double(GDK::Shellout)

            allow(self_update_shellout).to receive_messages(execute: self_update_shellout, success?: false)
            allow(system_update_shellout).to receive_messages(execute: system_update_shellout, success?: false)

            allow(GDK::Shellout).to receive(:new).with(%w[mise self-update -y]).and_return(self_update_shellout)
            allow(GDK::Shellout).to receive(:new).with('brew update && brew upgrade mise').and_return(system_update_shellout)
            allow(GDK::Shellout).to receive(:new).with('apt update && apt upgrade mise').and_return(system_update_shellout)

            expect(GDK::Output).to receive(:info).with("mise update unsuccessful. Please manually update mise to the latest version")

            updater.run
          end
        end
      end

      context 'when mise version has invalid format' do
        before do
          stub_mise_version("{\"version\":\"invalid-version-format\"}")
        end

        it 'handles ArgumentError and skips update' do
          expect(GDK::Shellout).not_to receive(:new).with(%w[mise self-update -y])
          expect(GDK::Output).to receive(:info).with("mise is already at version invalid-version-format, skipping update")

          updater.run
        end
      end

      context 'when mise version command fails' do
        before do
          allow(GDK::Shellout).to receive(:new).with(%w[mise version --json]).and_raise(Errno::ENOENT)
        end

        it 'handles missing mise gracefully' do
          expect { updater.run }.not_to raise_error
        end
      end

      context 'when mise version output is invalid JSON' do
        let(:mise_version_output) { 'invalid json' }

        it 'handles JSON parse errors gracefully' do
          expect { updater.run }.not_to raise_error
        end
      end
    end

    context 'when asdf is enabled' do
      before do
        allow(GDK).to receive_message_chain(:config, :mise, :enabled?).and_return(false)
        allow(GDK).to receive_message_chain(:config, :asdf, :opt_out?).and_return(false)
      end

      it 'sets asdf env vars' do
        expect(File).to receive(:write).with(described_class::COMBINED_TOOL_VERSIONS_FILE, anything)

        updater.run

        expect(ENV.fetch('ASDF_DEFAULT_TOOL_VERSIONS_FILENAME')).to eq(described_class::COMBINED_TOOL_VERSIONS_FILE)
        expect(ENV.fetch('ASDF_RUST_VERSION')).to eq('1.73.0')
        expect(ENV.fetch('RUST_WITHOUT')).to eq('rust-docs')
      end
    end

    context 'when should_update? returns false' do
      before do
        allow(updater).to receive(:should_update?).and_return(false)
      end

      it 'skips the update and returns a message' do
        expect(updater).to receive(:skip_message)
        expect(updater).not_to receive(:collect_tool_versions)

        updater.run
      end
    end
  end

  def stub_mise_version(version_output)
    shellout_double = instance_double(GDK::Shellout)
    allow(GDK::Shellout).to receive(:new).with(%w[mise version --json]).and_return(shellout_double)
    allow(shellout_double).to receive(:execute).with(display_output: false).and_return(shellout_double)
    allow(shellout_double).to receive(:read_stdout).and_return(version_output)
  end
end
