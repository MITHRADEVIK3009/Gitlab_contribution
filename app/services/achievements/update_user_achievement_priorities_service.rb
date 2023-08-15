# frozen_string_literal: true

module Achievements
  class UpdateUserAchievementPrioritiesService
    attr_reader :current_user, :user_achievements

    def initialize(current_user, user_achievements)
      @current_user = current_user
      @user_achievements = user_achievements
    end

    def execute
      return error_no_permissions unless allowed?

      responses = []

      Achievements::UserAchievement.transaction do
        # rubocop:disable CodeReuse/ActiveRecord
        current_user.user_achievements.prioritised.where.not(id: user_achievements.map(&:id)).update_all(priority: nil)
        # rubocop:enable CodeReuse/ActiveRecord

        responses = user_achievements.each_with_index.map do |user_achievement, index|
          Achievements::UpdateUserAchievementService.new(current_user, user_achievement, priority: index).execute
        end

        raise ActiveRecord::Rollback unless responses.all?(&:success?)
      end

      if responses.all?(&:success?)
        ServiceResponse.success(payload: user_achievements.map(&:reload))
      else
        error(responses)
      end
    end

    private

    def allowed?
      user_achievements.all? { |user_achievement| current_user&.can?(:update_user_achievement, user_achievement) }
    end

    def error(message)
      ServiceResponse.error(payload: user_achievements, message: Array(message))
    end

    def error_no_permissions
      error('You have insufficient permission to update all given user achievements')
    end
  end
end
