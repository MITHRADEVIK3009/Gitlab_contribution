# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Mutations::Achievements::UpdateUserAchievement, feature_category: :user_profile do
  include GraphqlHelpers

  let_it_be(:user) { create(:user) }
  let_it_be(:group) { create(:group) }
  let_it_be(:achievement) { create(:achievement, namespace: group) }
  let_it_be(:user_achievement) { create(:user_achievement, achievement: achievement, user: user) }

  let(:mutation) { graphql_mutation(:user_achievements_update, params) }
  let(:user_achievement_id) { user_achievement&.to_global_id }
  let(:params) { { user_achievement_id: user_achievement_id, **update_params } }
  let(:update_params) { {} }

  subject { post_graphql_mutation(mutation, current_user: current_user) }

  def mutation_response
    graphql_mutation_response(:user_achievements_update)
  end

  context 'when the user is not the user achievement owner' do
    let(:current_user) { create(:user) }

    it_behaves_like 'a mutation that returns a top-level access error'

    it 'does not update any achievements' do
      subject

      expect(user_achievement.reload.order).to eq(1)
    end
  end

  context 'when the user is the user achievement owner' do
    let(:current_user) { user }

    context 'when the params are invalid' do
      let(:user_achievement_id) { nil }

      it 'returns the validation error' do
        subject

        expect(graphql_errors.to_s).to include('invalid value for userAchievementId (Expected value to not be null)')
      end
    end

    context 'when the user_achievement_id is invalid' do
      let(:user_achievement_id) { "gid://gitlab/Achievements::UserAchievement/#{non_existing_record_id}" }

      it 'returns the validation error' do
        subject

        expect(graphql_errors.to_s)
          .to include("The resource that you are attempting to access does not exist or you don't have permission")
      end
    end

    context 'when the feature flag is disabled' do
      before do
        stub_feature_flags(achievements: false)
      end

      it 'returns the relevant error' do
        subject

        expect(graphql_errors.to_s)
          .to include("The resource that you are attempting to access does not exist or you don't have permission")
      end
    end

    context 'when updating order' do
      let(:update_params) { { order: 2 } }

      it 'updates the user achievement' do
        subject

        expect(user_achievement.reload.order).to eq(2)
      end

      it 'returns the user achievement' do
        subject

        expect(graphql_data_at(:user_achievements_update, :user_achievement, :id))
          .to eq(user_achievement.to_global_id.to_s)
      end
    end
  end
end
