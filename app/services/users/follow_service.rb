# frozen_string_literal: true

module Users
  class FollowService
    UNAUTHORIZED_FOLLOW = :unauthorized_follow
    ALREADY_FOLLOWING = :already_following

    def initialize(follower:, followee:)
      @follower = follower
      @followee = followee
    end

    def execute
      unless @follower.following_users_allowed?(@followee)
        ServiceResponse.error(message: _('Not authorized to follow users'), reason: UNAUTHORIZED_FOLLOW)
      end

      begin
        user_follower_user = Users::UserFollowUser.create(follower_id: @follower.id, followee_id: @followee.id)

        if user_follower_user.persisted?
          @follower.followees.reset
          ServiceResponse.success(payload: { user_follower_user: user_follower_user })
        else
          ServiceResponse.error(message: user_follower_user.errors.full_messages.join(', '))
        end
      rescue ActiveRecord::RecordNotUnique
        ServiceResponse.error(
          message: "Unable to follow user. You are already following #{@followee.username}.",
          reason: ALREADY_FOLLOWING
        )
      end
    end
  end
end
