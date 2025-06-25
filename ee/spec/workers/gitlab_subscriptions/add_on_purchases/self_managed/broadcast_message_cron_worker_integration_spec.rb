# frozen_string_literal: true

require 'spec_helper'

RSpec.describe 'BroadcastMessageCronWorker Integration', feature_category: :subscription_management do
  let(:worker) { GitlabSubscriptions::AddOnPurchases::SelfManaged::BroadcastMessageCronWorker.new }

  describe 'end-to-end broadcast message creation' do
    context 'with active trial license' do
      let(:expires_on) { 30.days.from_now.to_date }
      let(:license) { create(:license, trial: true, expires_at: expires_on) }

      before do
        allow(License).to receive(:with_valid_license).and_yield(license)

        # Mock the license methods and restrictions
        restrictions = instance_double(Hash)
        allow(restrictions).to receive(:[]).with(:trial).and_return(true)
        allow(license).to receive_messages(
          self_managed?: true,
          restrictions: restrictions,
          trial?: true,
          expired?: false,
          expires_at: expires_on
        )

        duo_amazon_q = instance_double(GitlabSubscriptions::AddOnPurchases::SelfManaged::LicenseAddOns::DuoAmazonQ)
        allow(GitlabSubscriptions::AddOnPurchases::SelfManaged::LicenseAddOns::DuoAmazonQ)
          .to receive(:new).with(restrictions).and_return(duo_amazon_q)
        allow(duo_amazon_q).to receive_messages(active?: true, expires_on: expires_on)
      end

      it 'creates a broadcast message that will be displayed' do
        expect { worker.perform }.to change { System::BroadcastMessage.count }.by(1)

        broadcast_message = System::BroadcastMessage.last

        expect(broadcast_message).to have_attributes(
          message: "GitLab Duo with Amazon Q - Trial ends on #{expires_on.strftime('%B %-d, %Y')}",
          broadcast_type: 'banner',
          theme: 'blue',
          starts_at: be_within(1.minute).of(Time.current),
          ends_at: be_within(1.minute).of(1.month.from_now)
        )
      end

      it 'creates a message that is currently active' do
        worker.perform

        broadcast_message = System::BroadcastMessage.last
        current_messages = System::BroadcastMessage.current_and_future_messages

        expect(current_messages).to include(broadcast_message)
      end
    end

    context 'with expired trial license' do
      let(:license) { create(:license, trial: true, expires_at: 1.day.ago) }

      before do
        allow(License).to receive(:with_valid_license).and_yield(license)

        # Mock the license methods and restrictions
        restrictions = instance_double(Hash)
        allow(restrictions).to receive(:[]).with(:trial).and_return(true)
        allow(license).to receive_messages(
          self_managed?: true,
          restrictions: restrictions,
          trial?: true,
          expired?: true,
          expires_at: 1.day.ago
        )

        duo_amazon_q = instance_double(GitlabSubscriptions::AddOnPurchases::SelfManaged::LicenseAddOns::DuoAmazonQ)
        allow(GitlabSubscriptions::AddOnPurchases::SelfManaged::LicenseAddOns::DuoAmazonQ)
          .to receive(:new).with(restrictions).and_return(duo_amazon_q)
        allow(duo_amazon_q).to receive(:active?).and_return(true)
      end

      it 'creates an expired trial broadcast message' do
        expect { worker.perform }.to change { System::BroadcastMessage.count }.by(1)

        broadcast_message = System::BroadcastMessage.last

        expect(broadcast_message).to have_attributes(
          message: "Your trial of Ultimate with GitLab Duo Enterprise has ended",
          broadcast_type: 'banner',
          theme: 'red'
        )
      end
    end

    context 'with no valid license' do
      before do
        allow(License).to receive(:with_valid_license).and_return(nil)
      end

      it 'does not create any broadcast message' do
        expect { worker.perform }.not_to change { System::BroadcastMessage.count }
      end
    end
  end
end
