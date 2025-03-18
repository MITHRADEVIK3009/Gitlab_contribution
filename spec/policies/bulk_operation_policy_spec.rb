# frozen_string_literal: true

require 'spec_helper'

RSpec.describe BulkOperationPolicy, feature_category: :team_planning do
  let_it_be(:user) { create(:user) }
  let_it_be(:admin) { create(:admin) }
  let_it_be(:other_user) { create(:user) }

  let(:bulk_operation) { create(:bulk_operation, user: user) }

  subject { described_class.new(current_user, bulk_operation) }

  describe 'read' do
    context 'with admin', :enable_admin_mode do
      let(:current_user) { admin }

      it { is_expected.to be_allowed(:read) }
    end

    context 'with author' do
      let(:current_user) { user }

      it { is_expected.to be_allowed(:read) }
    end

    context 'with other user' do
      let(:current_user) { other_user }

      it { is_expected.to be_disallowed(:read) }
    end

    context 'with anonymous' do
      let(:current_user) { nil }

      it { is_expected.to be_disallowed(:read) }
    end
  end
end
