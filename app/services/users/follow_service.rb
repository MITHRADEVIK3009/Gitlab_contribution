# frozen_string_literal: true

module Users
  class FollowService
    attr_accessor :current_user, :user

    def initialize(current_user, user)
      @current_user = current_user
      @user = user
    end

    def execute
      return false unless current_user.following_users_allowed?(user)

      begin
        followee = Users::UserFollowUser.create(follower_id: current_user.id, followee_id: user.id)
        current_user.followees.reset if followee.persisted?
        followee
      rescue ActiveRecord::RecordNotUnique
        nil
      end
    end
  end
end

Users::FollowService.prepend_mod_with('Users::FollowService')
