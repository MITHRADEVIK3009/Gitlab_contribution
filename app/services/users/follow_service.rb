# frozen_string_literal: true

module Users
  class FollowService
    attr_accessor :current_user, :user

    def initialize(current_user, user)
      @current_user = current_user
      @user = user
    end

    def execute
      return ServiceResponse.error(message: _('You cannot follow yourself.')) if current_user.id == user.id
      return ServiceResponse.error(message: _('You have disabled following.')) unless current_user.enabled_following

      unless user.enabled_following
        return ServiceResponse.error(message: _('The user you are trying to follow has disabled following.'))
      end

      begin
        user_follow_user = Users::UserFollowUser.create(follower_id: current_user.id, followee_id: user.id)
        if user_follow_user.persisted?
          current_user.followees.reset
          ServiceResponse.success(payload: user_follow_user)
        else
          ServiceResponse.error(payload: user_follow_user, message: user_follow_user.errors.full_messages.to_sentence)
        end
      rescue ActiveRecord::RecordNotUnique => error
        ServiceResponse.error(message: error.to_s)
      end
    end
  end
end

Users::FollowService.prepend_mod_with('Users::FollowService')
