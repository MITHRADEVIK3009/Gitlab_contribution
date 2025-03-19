# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Ci::PrepareBuildService, feature_category: :continuous_integration do
  describe '#execute' do
    let(:build) { create(:ci_build, :preparing) }

    subject { described_class.new(build).execute }

    before do
      allow(build).to receive(:prerequisites).and_return(prerequisites)
    end

    shared_examples 'build enqueueing' do
      it 'enqueues the build' do
        # the build should have enqueue_preparing called once per prereq
        expect(build).to receive(:enqueue_preparing).once

        subject
      end
    end

    context 'build has unmet prerequisites', :sidekiq_inline do
      let(:prerequisite) { double(complete!: true, name: 12345) }
      let(:prerequisites) { [prerequisite] }

      it 'completes each prerequisite' do
        # ensure worker is kicked off
        expect(::Ci::BuildPrerequisiteWorker)
          .to receive(:perform_async).once
        # Ensure worker drives prereq state
        expect(::Ci::BuildPrerequisiteState)
          .to receive(:complete!).once
        # ensure each prereq is executed by the worker
        expect(prerequisites).to all(receive(:complete!))

        subject
        # verify the prereq states are persisted
        expect(Ci::BuildPrerequisiteState.find_by(prereq_state: 12345).build_id).to eq(build.id)
      end

      include_examples 'build enqueueing'

      context 'prerequisites fail to complete' do
        before do
          allow(build).to receive(:enqueue_preparing).and_return(false)
        end

        it 'drops the build' do
          expect(build).to receive(:drop).with(:unmet_prerequisites).once

          subject
        end
      end

      context 'prerequisites raise an error' do
        before do
          allow(prerequisite).to receive(:complete!).and_raise Kubeclient::HttpError.new(401, 'unauthorized', nil)
        end

        it 'drops the build and notifies Sentry' do
          expect(build).to receive(:drop).with(:unmet_prerequisites).once
          expect(Gitlab::ErrorTracking).to receive(:track_exception)
            .with(instance_of(Kubeclient::HttpError), hash_including(build_id: build.id))

          subject
        end
      end
    end

    context 'build has no prerequisites' do
      let(:prerequisites) { [] }

      it 'spawns no workers' do
        expect(Ci::BuildPrepareWorker).not_to receive(:perform_async)
      end

      include_examples 'build enqueueing'
    end
  end
end
