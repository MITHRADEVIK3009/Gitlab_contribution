# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Users::FollowService, feature_category: :user_management do
  describe '#follow' do
    it 'follow another user' do
      user = create :user
      service = described_class.new(user)
      followee1 = create :user
      followee2 = create :user

      expect(user.followees).to be_empty

      expect(service.execute(followee1)).to be_truthy
      expect(service.execute(followee1)).to be_falsey

      expect(user.followees).to contain_exactly(followee1)

      expect(service.execute(followee2)).to be_truthy
      expect(service.execute(followee2)).to be_falsey

      expect(user.followees).to contain_exactly(followee1, followee2)
    end

    it 'follow itself is not possible' do
      user = create :user
      service = described_class.new(user)
      expect(user.followees).to be_empty

      expect(service.execute(user)).to be_falsey

      expect(user.followees).to be_empty
    end

    it 'does not follow if max followee limit is reached' do
      stub_const('Users::UserFollowUser::MAX_FOLLOWEE_LIMIT', 2)

      user = create(:user)
      service = described_class.new(user)
      Users::UserFollowUser::MAX_FOLLOWEE_LIMIT.times { service.execute(create(:user)) }

      followee = create(:user)
      user_follow_user = service.execute(followee)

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
      service = described_class.new(user)

      followee = create(:user)

      expect(service.execute(followee)).to eq(false)

      expect(user.following?(followee)).to be_falsey
    end

    it 'does not follow if followee user disabled following' do
      user = create(:user)
      service = described_class.new(user)

      followee = create(:user)
      followee.enabled_following = false

      expect(service.execute(followee)).to eq(false)

      expect(user.following?(followee)).to be_falsey
    end
  end
end
