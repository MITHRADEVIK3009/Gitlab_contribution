# frozen_string_literal: true

require 'spec_helper'

RSpec.describe GDK::Services::GitlabDocsHugo do
  describe '#name' do
    it 'returns gitlab-docs-hugo' do
      expect(subject.name).to eq('gitlab-docs-hugo')
    end
  end

  describe '#command' do
    it 'returns the command to run GitLab Docs Hugo' do
      expect(subject.command).to eq('support/exec-cd gitlab-docs-hugo hugo serve --cleanDestinationDir --baseURL http://127.0.0.1 --port 1313 --bind 127.0.0.1')
    end
  end

  describe '#enabled?' do
    it 'is disabled by default' do
      expect(subject.enabled?).to be(false)
    end
  end

  describe '#ready_message' do
    it 'returns the default ready message' do
      expect(subject.ready_message).to eq('GitLab Docs Hugo is available at http://127.0.0.1:1313.')
    end
  end
end
