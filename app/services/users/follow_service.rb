# frozen_string_literal: true

module Users
  class FollowService
    CANT_FOLLOW_SELF = :cant_follow_self
    YOU_DISABLED_FOLLOWING = :you_disabled_following
    THEY_DISABLED_FOLLOWING = :they_disabled_following
    ALREADY_FOLLOWING = :already_following

    attr_accessor :current_user, :user

    def initialize(current_user, user)
      @current_user = current_user
      @user = user
    end

    def execute
      return cant_follow_self if current_user.id == user.id
      return you_disabled_following unless current_user.enabled_following
      return they_disabled_following unless user.enabled_following

      begin
        user_follow_user = Users::UserFollowUser.create(follower_id: current_user.id, followee_id: user.id)
        if user_follow_user.persisted?
          current_user.followees.reset
          ServiceResponse.success(payload: user_follow_user)
        else
          ServiceResponse.error(payload: user_follow_user, message: user_follow_user.errors.full_messages.to_sentence)
        end
      rescue ActiveRecord::RecordNotUnique
        already_following
      end
    end

    def cant_follow_self
      ServiceResponse.error(message: _('You cannot follow yourself.'), reason: CANT_FOLLOW_SELF)
    end

    def you_disabled_following
      ServiceResponse.error(message: _('You have disabled following.'), reason: YOU_DISABLED_FOLLOWING)
    end

    def they_disabled_following
      ServiceResponse.error(message: _('The user you are trying to follow has disabled following.'),
        reason: THEY_DISABLED_FOLLOWING)
    end

    def already_following
      ServiceResponse.error(message: _('You are already following this user.'), reason: ALREADY_FOLLOWING)
    end
  end
end

Users::FollowService.prepend_mod_with('Users::FollowService')
