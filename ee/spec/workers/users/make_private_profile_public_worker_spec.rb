# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Users::MakePrivateProfilePublicWorker, type: :worker, feature_category: :user_profile do
  let_it_be(:admin) { create(:admin) }
  let_it_be(:user_with_private_profile_1) { create(:user, :private_profile) }
  let_it_be(:user_with_private_profile_2) { create(:user, :private_profile) }

  describe '#perform' do
    subject do
      described_class.new.perform(admin.id)
    end

    it 'makes private profiles public' do
      subject
      expect(user_with_private_profile_1.reload.private_profile?).to be false
      expect(user_with_private_profile_2.reload.private_profile?).to be false
    end
  end
end
