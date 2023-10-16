# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::ContributionsCalendar, feature_category: :user_profile do
  let_it_be_with_reload(:contributor) { create(:user) }
  let_it_be_with_reload(:current_user) { create(:user) }

  let_it_be(:public_group) do
    create(:group, :public) { |group| create(:group_member, user: contributor, group: group) }
  end

  let_it_be(:private_group) do
    create(:group, :private) do |group|
      create(:group_member, user: contributor, group: group)
      create(:group_member, user: current_user, group: group)
    end
  end

  let_it_be(:today) { Time.now.utc.to_date }
  let_it_be(:last_week) { today - 7.days }

  let(:calendar) { described_class.new(contributor, current_user) }

  before do
    stub_licensed_features(epics: true)
  end

  describe '#activity_dates' do
    subject(:activity_dates) { calendar.activity_dates }

    it "counts epic events" do
      create_epic_event(public_group, today)
      create_epic_event(private_group, today)
      create_epic_event(public_group, last_week)

      expect(activity_dates[today]).to eq(2)
    end
  end

  describe '#events_by_date' do
    subject(:events) { calendar.events_by_date(today) }

    it "returns epic events for a given date" do
      e1 = create_epic_event(public_group, today)
      e2 = create_epic_event(private_group, today)
      create_epic_event(public_group, last_week)

      expect(events).to contain_exactly(e1, e2)
    end
  end

  def create_epic_event(group, day, hour = 0, action = :created)
    epic = create(:epic, group: group, author: contributor)

    Event.create!(
      group: group,
      action: action,
      target_type: 'Epic',
      target_id: epic.id,
      author: contributor,
      created_at: DateTime.new(day.year, day.month, day.day, hour)
    )
  end
end
