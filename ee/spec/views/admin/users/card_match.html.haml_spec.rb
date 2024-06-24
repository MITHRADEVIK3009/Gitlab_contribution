# frozen_string_literal: true

require 'spec_helper'

RSpec.describe 'admin/users/card_match.html.haml', feature_category: :system_access do
  context 'when user is not banned or blocked' do
    let_it_be(:user) { build(:user, created_at: 1.day.ago) }
    let_it_be(:credit_card_validations) { build_list(:credit_card_validation, 1, user: user) }

    before do
      assign(:user, user)
      assign(:similar_credit_card_validations, Kaminari.paginate_array(credit_card_validations).page(1))
    end

    it 'renders without indicating that the user is banned or blocked' do
      render

      expect(rendered).not_to have_content('(banned)')
      expect(rendered).not_to have_content('(blocked)')
    end
  end

  context 'when user is banned' do
    let_it_be(:banned_user) { build(:user, :banned, created_at: 1.day.ago) }
    let_it_be(:credit_card_validations) { build_list(:credit_card_validation, 1, user: banned_user) }

    before do
      assign(:user, banned_user)
      assign(:similar_credit_card_validations, Kaminari.paginate_array(credit_card_validations).page(1))
    end

    it 'renders indicating that the user is banned' do
      render

      expect(rendered).to have_content(s_('(banned)'))
    end
  end

  context 'when user is blocked' do
    let_it_be(:blocked_user) { build(:user, :blocked, created_at: 1.day.ago) }
    let_it_be(:credit_card_validations) { build_list(:credit_card_validation, 1, user: blocked_user) }

    before do
      assign(:user, blocked_user)
      assign(:similar_credit_card_validations, Kaminari.paginate_array(credit_card_validations).page(1))
    end

    it 'renders indicating that the user is blocked' do
      render

      expect(rendered).to have_content(s_('(blocked)'))
    end
  end
end
