# frozen_string_literal: true

require 'spec_helper'

RSpec.describe ActivityPub::Projects::ReleasesSubscriptionService, feature_category: :release_orchestration do
  let_it_be(:project) { create(:project, :public) }
  let_it_be_with_reload(:existing_subscription) { create(:activity_pub_releases_subscription, project: project) }

  describe '#follow' do
    let(:service) { described_class.new(project, payload) }
    let(:payload) { nil }

    before do
      allow(ActivityPub::Projects::ReleasesSubscriptionWorker).to receive(:perform_async)
    end

    context 'with a valid payload' do
      let(:payload) do
        {
          '@context': 'https://www.w3.org/ns/activitystreams',
          id: 'https://example.com/new-actor#follow-1',
          type: 'Follow',
          actor: actor,
          object: 'https://localhost/our/project/-/releases'
        }.with_indifferent_access
      end

      let(:actor) { 'https://example.com/new-actor' }

      shared_examples 'valid follow request' do
        it 'sets the subscriber url' do
          service.follow
          expect(ActivityPub::ReleasesSubscription.last.subscriber_url).to eq 'https://example.com/new-actor'
        end

        it 'sets the payload' do
          service.follow
          expect(ActivityPub::ReleasesSubscription.last.payload).to eq payload
        end

        it 'sets the project' do
          service.follow
          expect(ActivityPub::ReleasesSubscription.last.project_id).to eq project.id
        end

        it 'saves the subscription' do
          expect { service.follow }.to change { ActivityPub::ReleasesSubscription.count }.by(1)
        end

        it 'returns true' do
          expect(service.follow).to be_truthy
        end
      end

      context 'when there is no subscription for that actor' do
        before do
          allow(ActivityPub::ReleasesSubscription).to receive(:find_by_subscriber_url).and_return(nil)
        end

        context 'when only the actor id is provided' do
          it_behaves_like 'valid follow request'

          it 'queues the subscription job' do
            service.follow
            expect(ActivityPub::Projects::ReleasesSubscriptionWorker).to have_received(:perform_async)
          end
        end

        context 'when the actor inbox is provided' do
          let(:actor) { { id: 'https://example.com/new-actor', inbox: 'https://example.com/new-actor/inbox' } }

          it_behaves_like 'valid follow request'

          it 'sets the inbox url' do
            service.follow
            expect(ActivityPub::ReleasesSubscription.last.subscriber_inbox_url).to eq 'https://example.com/new-actor/inbox'
          end

          it 'does not queue the subscription job' do
            expect(ActivityPub::Projects::ReleasesSubscriptionWorker).not_to have_received(:perform_async)
          end
        end
      end

      context 'when there is already a subscription for that actor' do
        before do
          allow(ActivityPub::ReleasesSubscription).to receive(:find_by_subscriber_url) { existing_subscription }
        end

        it 'does not save the subscription' do
          expect { service.follow }.not_to change { ActivityPub::ReleasesSubscription.count }
        end

        it 'does not queue the subscription job' do
          service.follow
          expect(ActivityPub::Projects::ReleasesSubscriptionWorker).not_to have_received(:perform_async)
        end

        it 'returns true' do
          expect(service.follow).to be_truthy
        end
      end
    end

    shared_examples 'invalid follow request' do
      it 'does not save the subscription' do
        expect { service.follow }.not_to change { ActivityPub::ReleasesSubscription.count }
      end

      it 'does not queue the subscription job' do
        service.follow
        expect(ActivityPub::Projects::ReleasesSubscriptionWorker).not_to have_received(:perform_async)
      end

      it 'sets an error' do
        service.follow
        expect(service.errors).not_to be_empty
      end

      it 'returns false' do
        expect(service.follow).to be_falsey
      end
    end

    context 'when actor is missing' do
      let(:payload) do
        {
          '@context': 'https://www.w3.org/ns/activitystreams',
          id: 'https://example.com/new-actor',
          type: 'Follow',
          object: 'https://localhost/our/project/-/releases'
        }.with_indifferent_access
      end

      it_behaves_like 'invalid follow request'
    end

    context 'when actor is an object with no id attribute' do
      let(:payload) do
        {
          '@context': 'https://www.w3.org/ns/activitystreams',
          id: 'https://example.com/new-actor',
          type: 'Follow',
          actor: { type: 'Person' },
          object: 'https://localhost/our/project/-/releases'
        }.with_indifferent_access
      end

      it_behaves_like 'invalid follow request'
    end

    context 'when actor is neither a string nor an object' do
      let(:payload) do
        {
          '@context': 'https://www.w3.org/ns/activitystreams',
          id: 'https://example.com/new-actor',
          type: 'Follow',
          actor: 27.13,
          object: 'https://localhost/our/project/-/releases'
        }.with_indifferent_access
      end

      it_behaves_like 'invalid follow request'
    end
  end

  describe '#unfollow' do
    let(:service) { described_class.new(project, payload) }
    let(:payload) { nil }

    context 'with a valid payload' do
      let(:payload) do
        {
          '@context': 'https://www.w3.org/ns/activitystreams',
          id: 'https://example.com/new-actor#unfollow-1',
          type: 'Undo',
          actor: actor,
          object: {
            id: 'https://example.com/new-actor#follow-1',
            type: 'Follow',
            actor: actor,
            object: 'https://localhost/our/project/-/releases'
          }
        }.with_indifferent_access
      end

      let(:actor) { 'https://example.com/new-actor' }

      context 'when there is a subscription for this actor' do
        before do
          allow(ActivityPub::ReleasesSubscription).to receive(:find_by_subscriber_url).and_return(existing_subscription)
          allow(existing_subscription).to receive(:destroy).and_return(true)
        end

        it 'deletes the subscription' do
          service.unfollow
          expect(existing_subscription).to have_received(:destroy)
        end

        it 'returns true' do
          expect(service.unfollow).to be_truthy
        end
      end

      context 'when there is no subscription for this actor' do
        before do
          allow(ActivityPub::ReleasesSubscription).to receive(:find_by_subscriber_url).and_return(nil)
        end

        it 'does not delete anything' do
          expect { service.unfollow }.not_to change { ActivityPub::ReleasesSubscription.count }
        end

        it 'returns true' do
          expect(service.unfollow).to be_truthy
        end
      end
    end

    shared_examples 'invalid unfollow request' do
      it 'does not delete anything' do
        expect { service.unfollow }.not_to change { ActivityPub::ReleasesSubscription.count }
      end

      it 'sets an error' do
        service.unfollow
        expect(service.errors).not_to be_empty
      end

      it 'returns false' do
        expect(service.unfollow).to be_falsey
      end
    end

    context 'when actor is missing' do
      let(:payload) do
        {
          '@context': 'https://www.w3.org/ns/activitystreams',
          id: 'https://example.com/new-actor#unfollow-1',
          type: 'Undo',
          object: {
            id: 'https://example.com/new-actor#follow-1',
            type: 'Follow',
            object: 'https://localhost/our/project/-/releases'
          }
        }.with_indifferent_access
      end

      it_behaves_like 'invalid unfollow request'
    end

    context 'when actor is an object with no id attribute' do
      let(:payload) do
        {
          '@context': 'https://www.w3.org/ns/activitystreams',
          id: 'https://example.com/new-actor#unfollow-1',
          actor: { type: 'Person' },
          type: 'Undo',
          object: {
            id: 'https://example.com/new-actor#follow-1',
            type: 'Follow',
            actor: { type: 'Person' },
            object: 'https://localhost/our/project/-/releases'
          }
        }.with_indifferent_access
      end

      it_behaves_like 'invalid unfollow request'
    end

    context 'when actor is neither a string nor an object' do
      let(:payload) do
        {
          '@context': 'https://www.w3.org/ns/activitystreams',
          id: 'https://example.com/new-actor#unfollow-1',
          actor: 27.13,
          type: 'Undo',
          object: {
            id: 'https://example.com/new-actor#follow-1',
            type: 'Follow',
            actor: 27.13,
            object: 'https://localhost/our/project/-/releases'
          }
        }.with_indifferent_access
      end

      it_behaves_like 'invalid unfollow request'
    end

    context "when actor tries to delete someone else's subscription" do
      let(:payload) do
        {
          '@context': 'https://www.w3.org/ns/activitystreams',
          id: 'https://example.com/actor#unfollow-1',
          type: 'Undo',
          actor: 'https://example.com/nasty-actor',
          object: {
            id: 'https://example.com/actor#follow-1',
            type: 'Follow',
            actor: existing_subscription.subscriber_url,
            object: 'https://localhost/our/project/-/releases'
          }
        }.with_indifferent_access
      end

      it 'does not delete anything' do
        expect { service.unfollow }.not_to change { ActivityPub::ReleasesSubscription.count }
      end

      it 'returns true' do
        expect(service.unfollow).to be_truthy
      end
    end
  end
end
