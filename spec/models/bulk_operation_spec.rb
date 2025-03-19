# frozen_string_literal: true

require 'spec_helper'

RSpec.describe BulkOperation, feature_category: :team_planning do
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
    it { is_expected.to validate_inclusion_of(:operation_type).in_array(described_class::ALLOWED_OPERATION_TYPES) }

    it 'has the allowlist of allowed target resources' do
      resources = described_class::ALLOWED_TARGET_RESOURCES
      is_expected.to validate_inclusion_of(:target_resource).in_array(resources).allow_nil
    end

    it 'validates the uniqueness of the UUID' do
      uuid = SecureRandom.uuid
      create(:bulk_operation, uuid: uuid)

      invalid_bulk_operation = build(:bulk_operation, uuid: uuid)
      expect(invalid_bulk_operation).to be_invalid
      expect(invalid_bulk_operation.errors[:uuid]).to contain_exactly('has already been taken')
    end
  end

  describe 'enums' do
    it { is_expected.to define_enum_for(:status).with_values([:pending, :running, :completed, :failed]) }
  end

  describe 'scopes' do
    describe '.notes_operations' do
      let!(:notes_operation) { create(:bulk_operation, target_resource: 'notes') }
      let!(:other_operation) { create(:bulk_operation, target_resource: nil) }

      it 'returns only notes operations' do
        expect(described_class.notes_operations).to contain_exactly(notes_operation)
      end
    end
  end

  describe 'factory' do
    it 'has a valid factory' do
      expect(build(:bulk_operation)).to be_valid
    end

    it 'has a valid notes factory' do
      expect(build(:bulk_operation, :notes)).to be_valid
    end
  end
end
