# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Mutations::Achievements::UpdateUserAchievementPriorities, feature_category: :user_profile do
  include GraphqlHelpers

  let_it_be(:user) { create(:user) }
  let_it_be(:group) { create(:group) }
  let_it_be(:achievement) { create(:achievement, namespace: group) }
  let_it_be(:user_achievement1) { create(:user_achievement, achievement: achievement, user: user) }
  let_it_be(:user_achievement2) { create(:user_achievement, achievement: achievement, user: user) }
  let_it_be(:user_achievement3) { create(:user_achievement, achievement: achievement, user: user) }

  let(:mutation) { graphql_mutation(:user_achievement_priorities_update, params) }
  let(:user_achievement_ids) { [user_achievement3, user_achievement1].map(&:to_global_id) }
  let(:params) { { user_achievement_ids: user_achievement_ids } }

  subject { post_graphql_mutation(mutation, current_user: current_user) }

  def mutation_response
    graphql_mutation_response(:user_achievement_priorities_update)
  end

  context 'when the user is not the user achievement owner' do
    let(:current_user) { create(:user) }

    it_behaves_like 'a mutation that returns top-level errors',
      errors: ["You can't update at least one of the given user achievements."]

    it 'does not update any achievements', :aggregate_failures do
      subject

      expect(user_achievement1.reload.priority).to be_nil
      expect(user_achievement2.reload.priority).to be_nil
      expect(user_achievement3.reload.priority).to be_nil
    end
  end

  context 'when the user is the user achievement owner' do
    let(:current_user) { user }

    context 'when the params are invalid' do
      let(:user_achievement_ids) { nil }

      it 'returns the validation error' do
        subject

        expect(graphql_errors.to_s).to include('invalid value for userAchievementIds (Expected value to not be null)')
      end
    end

    context 'when a user_achievement_id is invalid' do
      let(:user_achievement_ids) { ["gid://gitlab/Achievements::UserAchievement/#{non_existing_record_id}"] }

      it 'returns the validation error' do
        subject

        expect(graphql_errors.to_s)
          .to include("You can't update at least one of the given user achievements")
      end
    end

    context 'when updating priorities' do
      it 'updates only the given user achievements', :aggregate_failures do
        subject

        expect(user_achievement3.reload.priority).to eq(0)
        expect(user_achievement1.reload.priority).to eq(1)
        expect(user_achievement2.reload.priority).to be_nil
      end
    end
  end
end
