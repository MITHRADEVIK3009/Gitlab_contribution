# frozen_string_literal: true

require 'spec_helper'

RSpec.describe WorkItems::BulkNotesCreateWorker, feature_category: :team_planning do
  let_it_be(:user) { create(:user) }
  let_it_be(:project) { create(:project) }
  let_it_be(:issue1) { create(:issue, project: project) }
  let_it_be(:issue2) { create(:issue, project: project) }
  let_it_be(:operation_uuid) { Gitlab::UUID.v5("bulk_notes_#{Time.current.to_i}_#{user.id}") }

  let(:noteable_type) { 'issue' }
  let(:noteables) { [issue1, issue2] }
  let(:noteable_ids) { noteables.pluck(:iid) }
  let(:notes_params) do
    {
      note: 'Test note',
      internal: false
    }.to_json
  end

  subject(:worker) { described_class.new }

  describe '#perform' do
    context 'when user does not exist' do
      it 'returns without creating notes' do
        expect(Notes::CreateService).not_to receive(:new)

        worker.perform(non_existing_record_id, project.id, operation_uuid, noteable_type, noteable_ids, notes_params)
      end
    end

    context 'when project does not exist' do
      it 'returns without creating notes' do
        expect(Notes::CreateService).not_to receive(:new)

        worker.perform(user.id, non_existing_record_id, operation_uuid, noteable_type, noteable_ids, notes_params)
      end
    end

    context 'when noteable type is not allowed' do
      it 'raises an error' do
        expect { worker.perform(user.id, project.id, operation_uuid, 'MergeRequest', noteable_ids, notes_params) }
          .to raise_error(RuntimeError, 'Noteable type MergeRequest is not allowed')
      end
    end

    context 'when bulk operation is already completed' do
      let!(:bulk_operation) do
        create(:bulk_operation, :completed,
          uuid: Gitlab::UUID.v5(operation_uuid),
          operation_type: 'create',
          target_resource: 'notes',
          user: user
        )
      end

      it 'returns without creating notes' do
        expect(Notes::CreateService).not_to receive(:new)

        worker.perform(user.id, project.id, operation_uuid, noteable_type, noteable_ids, notes_params)
      end
    end

    context 'when all parameters are valid' do
      let(:mock_note) { build(:note) }
      let(:mock_service) { instance_double(Notes::CreateService) }

      before do
        noteables.each do |noteable|
          allow(Ability).to receive(:allowed?).with(user, :create_note, noteable).and_return(true)
        end

        allow(Notes::CreateService).to receive(:new).and_return(mock_service)
        allow(mock_service).to receive(:execute).and_return(mock_note)
        allow(mock_note).to receive(:persisted?).and_return(true)
      end

      context 'when notes are created' do
        before do
          # Create several notes and make mocked Notes::CreateService return different notes on each execution
          mocked_list_of_created_notes = []
          noteables.count.times { mocked_list_of_created_notes << create(:note) }

          allow(mock_service).to receive(:execute).and_return(*mocked_list_of_created_notes)
        end

        it 'creates a bulk operation and notes' do
          expect { worker.perform(user.id, project.id, operation_uuid, noteable_type, noteable_ids, notes_params) }
            .to change { BulkOperation.count }.by(1)
            .and change { Notes::NoteBulkOperation.count }.by(2)

          bulk_operation = BulkOperation.last
          expect(bulk_operation).to be_completed
          expect(bulk_operation.notes.count).to eq(2)
        end
      end

      context 'when note creation fails' do
        before do
          allow(mock_note).to receive(:persisted?).and_return(false)
        end

        it 'marks bulk operation as completed but does not associate failed notes' do
          expect { worker.perform(user.id, project.id, operation_uuid, noteable_type, noteable_ids, notes_params) }
            .to change { BulkOperation.count }.by(1)
            .and not_change { Notes::NoteBulkOperation.count }

          bulk_operation = BulkOperation.last
          expect(bulk_operation).to be_completed
          expect(bulk_operation.notes.count).to eq(0)
        end
      end

      context 'when an error occurs' do
        before do
          allow(mock_service).to receive(:execute).and_raise(StandardError, 'Something went wrong')
        end

        it 'marks bulk operation as failed and re-raises the error' do
          expect { worker.perform(user.id, project.id, operation_uuid, noteable_type, noteable_ids, notes_params) }
            .to raise_error(StandardError, 'Something went wrong')

          bulk_operation = BulkOperation.last
          expect(bulk_operation).to be_failed
        end
      end
    end
  end

  it_behaves_like 'an idempotent worker' do
    let(:job_args) { [user.id, project.id, operation_uuid, noteable_type, noteable_ids, notes_params] }
  end
end
