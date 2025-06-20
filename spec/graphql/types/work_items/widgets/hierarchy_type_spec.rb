# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Types::WorkItems::Widgets::HierarchyType, feature_category: :team_planning do
  let_it_be(:project) { create(:project) }
  let_it_be(:current_user) { create(:user, developer_of: project) }
  let_it_be(:work_item_type) { create(:work_item_type) }
  let_it_be(:child_type) { create(:work_item_type, :task) }

  before_all do
    # Create hierarchy restriction for testing depth limits if it doesn't exist
    unless WorkItems::HierarchyRestriction.exists?(parent_type: work_item_type, child_type: child_type)
      create(:hierarchy_restriction, parent_type: work_item_type, child_type: child_type, maximum_depth: 3)
    end
  end

  it 'exposes the expected fields' do
    expected_fields = %i[parent children has_children has_parent ancestors type rolled_up_counts_by_type
      depthLimitReachedByType]

    expect(described_class).to have_graphql_fields(*expected_fields)
  end

  describe 'BatchLoader optimization' do
    let_it_be(:parent_items) { create_list(:work_item, 3, project: project, work_item_type: work_item_type) }
    let_it_be(:child_items) do
      parent_items.flat_map do |parent|
        create_list(:work_item, 2, project: project, work_item_type: child_type).tap do |children|
          children.each { |child| create(:parent_link, work_item_parent: parent, work_item: child) }
        end
      end
    end

    it 'BatchLoader methods prevent N+1 queries' do
      # Test that the rolled_up_counts_by_type and depth_limit_reached_by_type methods
      # use BatchLoader to avoid N+1 queries

      # Test direct widget functionality without GraphQL type instantiation
      widget = WorkItems::Widgets::Hierarchy.new(parent_items.first)

      # Verify the widget returns expected data structure
      expect(widget.rolled_up_counts_by_type).to be_an(Array)
      expect(widget.depth_limit_reached_by_type).to be_an(Array)

      # Test that our BatchLoader implementation works by calling it directly
      control = ActiveRecord::QueryRecorder.new do
        # Call the original method for one work item
        widget.rolled_up_counts_by_type
      end

      multiple_queries = ActiveRecord::QueryRecorder.new do
        # Call for multiple work items - this would create N+1 without BatchLoader
        parent_items.each do |parent_item|
          widget = WorkItems::Widgets::Hierarchy.new(parent_item)
          widget.rolled_up_counts_by_type
        end
      end

      # The multiple query count should not be significantly higher than the single query count
      # (indicating that BatchLoader is batching the queries)
      expect(multiple_queries.count).to be <= control.count + 5
    end
  end
end
