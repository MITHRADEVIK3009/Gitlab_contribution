# frozen_string_literal: true

require 'spec_helper'

RSpec.describe BulkOperations::NoteBulkOperation, feature_category: :team_planning do
  describe 'associations' do
    it { is_expected.to belong_to(:bulk_operation) }
    it { is_expected.to belong_to(:note) }
  end
end
