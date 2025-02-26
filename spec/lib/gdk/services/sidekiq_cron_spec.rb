# frozen_string_literal: true

require 'spec_helper'

RSpec.describe GDK::Services::SidekiqCron do
  describe '#name' do
    it 'return sidekiq-cron' do
      expect(subject.name).to eq('sidekiq-cron')
    end
  end

  describe '#command' do
    it 'returns the necessary command to run GitLab Sidekiq cron service' do
      expect(subject.command).to eq(%(support/exec-cd gitlab bin/sidekiq-cluster cronjob --timeout 10))
    end
  end

  describe '#disabled?' do
    it 'is disabled by default' do
      expect(subject.enabled?).to be false
    end
  end
end
