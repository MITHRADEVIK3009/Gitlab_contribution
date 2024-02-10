# frozen_string_literal: true

require 'spec_helper'

RSpec.describe ActivityPub::Projects::PublishReleaseActivitiesWorker, feature_category: :release_orchestration do
  let(:worker) { described_class.new }

  let(:release) { build_stubbed(:release) }

  let(:event) do
    ::Projects::ReleasePublishedEvent.new(data: HashWithIndifferentAccess.new(release_id: release.id))
  end

  let(:service) do
    instance_double(ActivityPub::Projects::SendReleaseActivitiesService, has_pending_subscriptions?: has_more,
      execute: true)
  end

  let(:serializer) { instance_double(ActivityPub::PublishReleaseActivitySerializer, represent: payload) }
  let(:has_more) { true }

  let(:payload) do
    {
      '@context': 'https://www.w3.org/ns/activitystreams',
      id: 'http://example.com/activity',
      type: 'Create',
      actor: 'http://example.com/actor',
      object: {
        id: 'http://example.com/release',
        type: 'Application'
      }
    }
  end

  before do
    allow(ActivityPub::Projects::SendReleaseActivitiesService).to receive(:new) { service }
    allow(ActivityPub::PublishReleaseActivitySerializer).to receive(:new) { serializer }
    allow(described_class).to receive(:perform_async)
  end

  shared_examples_for 'successful run' do
    it 'serializes the activity' do
      expect(serializer).to have_received(:represent)
    end

    it 'calls the activity sending service' do
      expect(ActivityPub::Projects::SendReleaseActivitiesService).to have_received(:new).with(release, payload)
      expect(service).to have_received(:execute)
    end
  end

  describe '#handle_event' do
    describe 'when the release exists' do
      before do
        allow(Release).to receive(:find_by_id) { release }
        worker.handle_event(event)
      end

      describe 'when the job sent the last activities' do
        let(:has_more) { false }

        it_behaves_like 'successful run'

        it 'does not queue an other run' do
          expect(described_class).not_to have_received(:perform_async)
        end
      end

      describe 'when there is still more work to do' do
        it_behaves_like 'successful run'

        it 'queues an other run' do
          expect(described_class).to have_received(:perform_async)
        end
      end
    end

    describe 'when the release does not exist' do
      before do
        worker.handle_event(event)
      end

      it 'does not call the activity sending service' do
        expect(service).not_to have_received(:execute)
      end

      it 'does not queue an other run' do
        expect(described_class).not_to have_received(:perform_async)
      end
    end
  end
end
