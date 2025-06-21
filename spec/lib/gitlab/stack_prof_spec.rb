# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::StackProf, feature_category: :shared do
  describe '.install' do
    subject(:install) { described_class.install }

    it "initiates a startup hook on non-Sidekiq processes" do
      allow(Gitlab::Runtime).to receive(:sidekiq?).and_return(false)
      allow(Gitlab::Cluster::LifecycleEvents).to receive(:on_worker_start)

      expect(Gitlab::Cluster::LifecycleEvents).to receive(:on_worker_start)

      install
    end

    it "initiates a startup hook on Sidekiq processes" do
      sidekiq_config = instance_double(Sidekiq::Config, "Sidekiq Config")

      allow(Gitlab::Runtime).to receive(:sidekiq?).and_return(true)
      allow(Sidekiq).to receive(:configure_server).and_yield(sidekiq_config)

      expect(Gitlab::Cluster::LifecycleEvents).not_to receive(:on_worker_start)
      expect(sidekiq_config).to receive(:on).with(:startup).and_yield

      install
    end
  end
end
