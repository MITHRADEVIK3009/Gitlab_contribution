# frozen_string_literal: true

require 'spec_helper'

RSpec.describe GitlabSubscriptions::AddOnPurchases::SelfManaged::BroadcastMessageCronWorker, feature_category: :subscription_management do
  it_behaves_like 'worker with data consistency', described_class, data_consistency: :sticky

  it { is_expected.to include_module(CronjobQueue) }
  it { expect(described_class.get_feature_category).to eq(:subscription_management) }

  # Test that the worker is now idempotent
  it { expect(described_class).to be_idempotent }

  describe '#perform' do
    subject(:worker) { described_class.new }

    let(:license) { create(:license) }
    let(:service) { instance_double(GitlabSubscriptions::AddOnPurchases::SelfManaged::BroadcastMessageService) }

    before do
      allow(License).to receive(:with_valid_license).and_yield(license)
      allow(GitlabSubscriptions::AddOnPurchases::SelfManaged::BroadcastMessageService)
        .to receive(:new).with(license).and_return(service)
      allow(service).to receive(:execute)
    end

    it 'calls the broadcast message service with the license' do
      worker.perform

      expect(GitlabSubscriptions::AddOnPurchases::SelfManaged::BroadcastMessageService)
        .to have_received(:new).with(license)
      expect(service).to have_received(:execute)
    end

    context 'when no valid license exists' do
      before do
        allow(License).to receive(:with_valid_license).and_return(nil)
      end

      it 'does not call the broadcast message service' do
        worker.perform

        expect(GitlabSubscriptions::AddOnPurchases::SelfManaged::BroadcastMessageService)
          .not_to have_received(:new)
        expect(service).not_to have_received(:execute)
      end
    end

    context 'when verifying idempotency' do
      it 'is marked as idempotent' do
        expect(described_class).to be_idempotent
      end

      it 'can be called multiple times safely' do
        # This test verifies the worker can be retried without side effects
        # The actual deduplication logic is tested in the service spec
        expect { worker.perform }.not_to raise_error
        expect { worker.perform }.not_to raise_error
      end
    end
  end
end
