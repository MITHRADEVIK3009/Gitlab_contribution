# frozen_string_literal: true

require 'spec_helper'

RSpec.describe GDK::ToolVersionsUpdater do
  subject(:updater) { described_class.new }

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
      allow(GDK.config).to receive_message_chain(:mise, :enabled?).and_return(true)
      allow(GDK.config).to receive_message_chain(:asdf, :opt_out?).and_return(false)

      allow(described_class).to receive(:enabled_services).and_return(%w[gitaly])

      allow(updater).to receive(:git_fetch_version_files)
      allow(updater).to receive(:install_tools)
      allow(updater).to receive(:cleanup)

      allow(updater).to receive(:http_get).with(gitlab_url).and_return("nodejs 20.12.2\nruby 3.3.7 3.2.4\nyarn 1.22.19")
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

    it 'writes correct tool versions to combined file excluding ruby' do
      expected_content = <<~CONTENT
        golang 1.23.6 1.24.1
        nodejs 20.12.2
        yarn 1.22.19
        markdownlint-cli2 0.17.1
        vale 3.9.3
      CONTENT

      expect(File).to receive(:write).with(described_class::COMBINED_TOOL_VERSIONS_FILE, expected_content)

      updater.run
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
end
