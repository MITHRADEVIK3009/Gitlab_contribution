# frozen_string_literal: true

module Users
  class FollowService < BaseService
    def initialize(params):
      @follower = params[:follower]
      @followee = params[:followee]
    end

    def execute

      unless following_users_allowed?(@follower, @followee)
        ServiceResponse.error(message: 'Unable to follow the user, operation not allowed')
      end

      begin
        followee = Users::UserFollowUser.create(
          follower_id: @follower.id,
          followee_id: @followee.id
        )
        @follower.followees.reset if followee.persisted?
        ServiceResponse.success(payload: { followee: followee })
      rescue ActiveRecord::RecordNotUnique
        ServiceResponse.error(message: 'Unable to follow the user, user is invalid or not unique')
      end
    end

    private

    def following_users_allowed?(follower, followee)
      return false if follower.id == followee.id

      follower.enabled_following && followee.enabled_following
    end

  end
end
