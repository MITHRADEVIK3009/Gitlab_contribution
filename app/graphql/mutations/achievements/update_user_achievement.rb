# frozen_string_literal: true

module Mutations
  module Achievements
    class UpdateUserAchievement < BaseMutation
      graphql_name 'UserAchievementsUpdate'

      include Gitlab::Graphql::Authorize::AuthorizeResource

      field :user_achievement,
        ::Types::Achievements::UserAchievementType,
        null: true,
        description: 'Achievement award.'

      argument :user_achievement_id, ::Types::GlobalIDType[::Achievements::UserAchievement],
        required: true,
        description: 'Global ID of the user achievement being updated.'

      argument :order, GraphQL::Types::Int,
        required: false,
        description: 'Order index for the user achievement.'

      authorize :update_user_achievement

      ARGUMENT_ABILITIES = {
        order: :update_owned_user_achievement
      }.freeze

      def resolve(args)
        user_achievement = authorized_find!(id: args.delete(:user_achievement_id))

        args.each do |arg, _|
          if ARGUMENT_ABILITIES.key?(arg.to_sym) &&
              !Ability.allowed?(current_user, ARGUMENT_ABILITIES[arg.to_sym], user_achievement)
            raise Gitlab::Graphql::Errors::ArgumentError, "You can't update '#{arg}' on this user achievement"
          end
        end

        result = ::Achievements::UpdateUserAchievementService.new(current_user, user_achievement, args).execute
        { user_achievement: result.payload, errors: result.errors }
      end

      def find_object(id:)
        GitlabSchema.object_from_id(id, expected_type: ::Achievements::UserAchievement)
      end
    end
  end
end
