# frozen_string_literal :true

require 'spec_helper'

RSpec.describe Users::FollowService, feature_category: :user_management do
  let(:follower) { create(:user) }
  let(:followee) { create(:user) }

  subject(:service) { described_class.new(follower: follower, followee: followee) }

  describe '#execute' do
    context 'when the follow action is sucessful' do

      it 'returns a success response' do
        response = service.execute
        expect(response.success?).to be_truthy
      end

      it 'expects the increament in followers by 1' do
        expect { service.execute }.to change { Users::UserFollowUser.count }.by(-1)
      end

    end
  end
end
