# frozen_string_literal: true

require "spec_helper"

RSpec.describe GDK::Diagnostic::Version do
  describe 'when gdk is not outdated' do
    describe '#success?' do
      it { expect(subject.success?).to be(true) }
    end

    describe '#detail' do
      it { expect(subject.detail).to be_nil }
    end
  end

  describe 'when gdk is outdated' do
    let(:version_checker) do
      current_commit = GDK::VersionChecker::GitCommit.new(sha: 'abc123', timestamp: DateTime.now - 10)
      latest_main_commit = GDK::VersionChecker::GitCommit.new(sha: 'abc123', timestamp: DateTime.now)
      instance_double(
        GDK::VersionChecker,
        current_commit: current_commit,
        latest_main_commit: latest_main_commit,
        diff_message: format(
          GDK::VersionChecker::DIFF_FORMAT,
          current_commit: current_commit.sha,
          latest_main_commit: latest_main_commit.sha,
          main_branch: 'main',
          diff: '10 commits behind'
        ).strip
      )
    end

    before do
      allow(GDK::VersionChecker)
        .to receive(:new)
        .and_return(version_checker)
    end

    describe '#success?' do
      it { expect(subject.success?).to be(false) }
    end

    describe '#detail' do
      it { expect(subject.detail).to eq(<<~MESSAGE) }
        An update for GDK is available.
          - The latest commit of your GDK is 9 days old.
          - Current commit (abc123) is 10 commits behind origin/main (abc123)
      MESSAGE
    end
  end
end
