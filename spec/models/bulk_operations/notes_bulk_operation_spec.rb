# frozen_string_literal: true

require 'spec_helper'

RSpec.describe BulkOperations::NotesBulkOperation, feature_category: :team_planning do
  describe 'associations' do
    it { is_expected.to belong_to(:user) }
    it { is_expected.to belong_to(:namespace) }

    it { is_expected.to have_many(:note_bulk_operations) }
    it { is_expected.to have_many(:notes).through(:note_bulk_operations) }
  end

  describe 'validations' do
    it { is_expected.to validate_presence_of(:uuid) }
    it { is_expected.to validate_presence_of(:namespace) }
    it { is_expected.not_to validate_presence_of(:user) }
    it { is_expected.to validate_presence_of(:operation_type) }

    it 'validates the uniqueness of the UUID' do
      uuid = SecureRandom.uuid
      create(:notes_bulk_operation, uuid: uuid)

      invalid_bulk_operation = build(:notes_bulk_operation, uuid: uuid)
      expect(invalid_bulk_operation).to be_invalid
      expect(invalid_bulk_operation.errors[:uuid]).to contain_exactly('has already been taken')
    end
  end

  describe 'enums' do
    it { is_expected.to define_enum_for(:status).with_values([:pending, :running, :completed, :failed]) }
  end

  describe 'factory' do
    it 'has a valid factory' do
      expect(build(:notes_bulk_operation)).to be_valid
    end
  end
end
