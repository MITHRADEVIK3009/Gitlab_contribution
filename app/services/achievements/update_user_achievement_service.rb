# frozen_string_literal: true

module Achievements
  class UpdateUserAchievementService
    attr_reader :current_user, :user_achievement, :params

    PARAM_ABILITIES = {
      priority: :update_owned_user_achievement
    }.freeze

    def initialize(current_user, user_achievement, params)
      @current_user = current_user
      @user_achievement = user_achievement
      @params = params
    end

    def execute
      return error_no_permissions unless allowed?

      if user_achievement.update(params)
        ServiceResponse.success(payload: user_achievement)
      else
        error_updating
      end
    end

    private

    def allowed?
      return false unless current_user&.can?(:update_user_achievement, user_achievement)

      params.all? do |param, _|
        !PARAM_ABILITIES.key?(param.to_sym) ||
          Ability.allowed?(current_user, PARAM_ABILITIES[param.to_sym], user_achievement)
      end
    end

    def error_no_permissions
      error('You have insufficient permission to update this user achievement')
    end

    def error(message)
      ServiceResponse.error(payload: user_achievement, message: Array(message))
    end

    def error_updating
      error(user_achievement&.errors&.full_messages || 'Failed to update user achievement')
    end
  end
end
