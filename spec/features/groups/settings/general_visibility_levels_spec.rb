# frozen_string_literal: true

require 'spec_helper'

RSpec.describe 'General visibility level', feature_category: :groups_and_projects do
  let_it_be(:parent_group) { create(:group, :public) }
  let_it_be(:user) { create(:user).tap { |user| parent_group.add_owner(user) } }

  before do
    sign_in(user)
  end

  context 'with multiple restricted visibility levels' do
    before do
      stub_application_setting(restricted_visibility_levels: Gitlab::VisibilityLevel.values)
    end

    it 'shows warning of restricted visibility levels' do
      visit edit_group_path(parent_group)

      expect(page).to have_content(
        'The following visibility levels have been restricted by the administrator: Private, Internal, Public'
      )
    end
  end

  context 'with restricted visibility level public' do
    before do
      stub_application_setting(restricted_visibility_levels: [Gitlab::VisibilityLevel.string_options['public']])
    end

    it 'shows warning of restricted visibility levels' do
      visit edit_group_path(parent_group)

      expect(page).to have_content('The following visibility level have been restricted by the administrator: Public')
    end
  end

  context 'without restricted visibility levels' do
    it 'does not show warning of restricted visibility levels' do
      visit edit_group_path(parent_group)

      expect(page).not_to have_content('The following visibility levels have been restricted by the administrator:')
    end
  end
end
