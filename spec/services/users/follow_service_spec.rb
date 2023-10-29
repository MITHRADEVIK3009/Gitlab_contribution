# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Users::FollowService, feature_category: :user_management do
  describe '#follow' do
    it 'follow another user' do
      user = create :user
      followee1 = create :user
      followee2 = create :user

      expect(user.followees).to be_empty

      expect(described_class.new(user, followee1).execute).to be_truthy
      expect(described_class.new(user, followee1).execute).to be_falsey

      expect(user.followees).to contain_exactly(followee1)

      expect(described_class.new(user, followee2).execute).to be_truthy
      expect(described_class.new(user, followee2).execute).to be_falsey

      expect(user.followees).to contain_exactly(followee1, followee2)
    end

    it 'follow itself is not possible' do
      user = create :user
      expect(user.followees).to be_empty

      expect(described_class.new(user, user).execute).to be_falsey

      expect(user.followees).to be_empty
    end

    it 'does not follow if max followee limit is reached' do
      stub_const('Users::UserFollowUser::MAX_FOLLOWEE_LIMIT', 2)

      user = create(:user)
      Users::UserFollowUser::MAX_FOLLOWEE_LIMIT.times { described_class.new(user, create(:user)).execute }

      followee = create(:user)
      user_follow_user = described_class.new(user, followee).execute

      expect(user_follow_user).not_to be_persisted
      expected_message = format(
        _("You can't follow more than %{limit} users. To follow more users, unfollow some others."),
        limit: Users::UserFollowUser::MAX_FOLLOWEE_LIMIT)
      expect(user_follow_user.errors.messages[:base].first).to eq(expected_message)

      expect(user.following?(followee)).to be_falsey
    end

    it 'does not follow if user disabled following' do
      user = create(:user)
      user.enabled_following = false
      followee = create(:user)

      expect(described_class.new(user, followee).execute).to eq(false)

      expect(user.following?(followee)).to be_falsey
    end

    it 'does not follow if followee user disabled following' do
      user = create(:user)
      followee = create(:user)
      followee.enabled_following = false

      expect(described_class.new(user, followee).execute).to eq(false)

      expect(user.following?(followee)).to be_falsey
    end
  end
end
