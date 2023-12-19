# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Users::FollowService, feature_category: :user_management do
  describe '#execute' do
    it 'follow another user' do
      user = create :user
      followee1 = create :user
      followee2 = create :user

      expect(user.followees).to be_empty

      expect(described_class.new(user, followee1).execute.success?).to be_truthy
      expect(described_class.new(user, followee1).execute.success?).to be_falsey

      expect(user.followees).to contain_exactly(followee1)

      expect(described_class.new(user, followee2).execute.success?).to be_truthy
      expect(described_class.new(user, followee2).execute.success?).to be_falsey

      expect(user.followees).to contain_exactly(followee1, followee2)
    end

    it 'follow itself is not possible' do
      user = create :user
      expect(user.followees).to be_empty

      expect(described_class.new(user, user).execute.message).to eq _('You cannot follow yourself.')

      expect(user.followees).to be_empty
    end

    it 'does not follow if max followee limit is reached' do
      stub_const('Users::UserFollowUser::MAX_FOLLOWEE_LIMIT', 2)

      user = create(:user)
      Users::UserFollowUser::MAX_FOLLOWEE_LIMIT.times { described_class.new(user, create(:user)).execute }

      followee = create(:user)
      service_response = described_class.new(user, followee).execute

      expect(service_response.payload).not_to be_persisted
      expected_message = format(
        _("You can't follow more than %{limit} users. To follow more users, unfollow some others."),
        limit: Users::UserFollowUser::MAX_FOLLOWEE_LIMIT)
      expect(service_response.message).to eq(expected_message)

      expect(user.following?(followee)).to be_falsey
    end

    it 'does not follow if user disabled following' do
      user = create(:user)
      user.enabled_following = false
      followee = create(:user)

      expect(described_class.new(user, followee).execute.message).to eq _('You have disabled following.')

      expect(user.following?(followee)).to be_falsey
    end

    it 'does not follow if followee user disabled following' do
      user = create(:user)
      followee = create(:user)
      followee.enabled_following = false

      expect(described_class.new(user,
        followee).execute.message).to eq _('The user you are trying to follow has disabled following.')

      expect(user.following?(followee)).to be_falsey
    end
  end
end
