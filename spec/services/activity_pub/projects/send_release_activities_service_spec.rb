# frozen_string_literal: true

require 'spec_helper'

RSpec.describe ActivityPub::Projects::SendReleaseActivitiesService, feature_category: :release_orchestration do
  let_it_be(:release) { create(:release, released_at: Time.current) }
  let_it_be(:shared_inbox) { 'http://example.com/shared-inbox' }
  let_it_be(:individual_inbox) { 'http://example.com/actor/inbox' }

  let_it_be_with_reload(:existing_subscription_with_shared_inbox) do
    create_list(:activity_pub_releases_subscription, 2, {
      shared_inbox_url: shared_inbox,
      project: release.project,
      created_at: 1.month.ago,
      updated_at: 1.month.ago
    })
  end

  let_it_be_with_reload(:existing_individual_subscription) do
    create(:activity_pub_releases_subscription, {
      subscriber_inbox_url: individual_inbox,
      project: release.project,
      created_at: 1.month.ago,
      updated_at: 1.month.ago
    })
  end

  let(:activity) do
    {
      id: 'http://example.com/activity',
      '@context': 'https://www.w3.org/ns/activitystreams',
      type: 'Create',
      actor: 'http://example.com/actor',
      object: {
        id: 'http://example.com/release',
        type: 'Application'
      }
    }
  end

  let(:service) { described_class.new(release, activity) }

  before do
    allow(service).to receive(:upload_activity).and_return(true)
  end

  describe '#execute' do
    describe 'when there are pending subscriptions with shared inbox' do
      before do
        service.execute
      end

      it 'sends activities to the shared inbox' do
        expect(service).to have_received(:upload_activity).with(activity, shared_inbox)
      end

      it 'updates subscription with shared inbox' do
        expect(ActivityPub::ReleasesSubscription.with_shared_inbox.pending_notification(release)).to be_empty
      end

      it 'does not update subscription with individual inbox' do
        expect(ActivityPub::ReleasesSubscription.without_shared_inbox.pending_notification(release).count).to eq 1
      end

      it 'says there may be more subscriptions to proceed' do
        expect(service.has_pending_subscriptions?).to be_truthy
      end
    end

    describe 'when there are pending subscriptions without shared inbox' do
      before do
        ActivityPub::ReleasesSubscription.with_shared_inbox.touch_all
        service.execute
      end

      it 'sends activities to the individual inboxes' do
        expect(service).to have_received(:upload_activity).with(activity, individual_inbox)
      end

      it 'updates subscription with individual inbox' do
        expect(ActivityPub::ReleasesSubscription.without_shared_inbox.pending_notification(release).count).to eq 0
      end

      it 'says there may be more subscriptions to proceed' do
        expect(service.has_pending_subscriptions?).to be_truthy
      end
    end

    describe 'when there is not more pending subscription' do
      before do
        ActivityPub::ReleasesSubscription.touch_all
        service.execute
      end

      it 'does not send any activity' do
        expect(service).not_to have_received(:upload_activity)
      end

      it 'says there is no more subscriptions to proceed' do
        expect(service.has_pending_subscriptions?).to be_falsey
      end
    end
  end
end
