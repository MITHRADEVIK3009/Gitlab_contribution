# frozen_string_literal: true

require 'spec_helper'

RSpec.describe BulkOperations::NoteBulkOperation, feature_category: :team_planning do
  describe 'associations' do
    it { is_expected.to belong_to(:bulk_operation) }
    it { is_expected.to belong_to(:note) }
  end

  describe '#ensure_namespace_id' do
    let_it_be(:bulk_operation) { create(:bulk_operation) }
    let_it_be(:note) { create(:note) }
    let(:note_bulk_operation) do
      build(:note_bulk_operation, bulk_operation: bulk_operation, note_id: note.id, namespace_id: namespace_id)
    end

    subject(:save!) { note_bulk_operation.save! }

    context 'when namespace_id is null' do
      let(:namespace_id) { nil }

      it 'changes the namespace_id' do
        expect { save! }.to change { note_bulk_operation.namespace_id }.from(nil).to(bulk_operation.namespace_id)
      end
    end

    context 'when namespace_id is already set' do
      let(:namespace_id) { create(:namespace).id }

      it "doesn't change the namespace_id" do
        expect { save! }.not_to change { note_bulk_operation.namespace_id }
      end
    end
  end
end
