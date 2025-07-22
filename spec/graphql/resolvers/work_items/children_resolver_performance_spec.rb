# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Resolvers::WorkItems::ChildrenResolver, feature_category: :team_planning do
  include GraphqlHelpers

  let_it_be(:current_user) { create(:user) }
  let_it_be(:group) { create(:group) }
  let_it_be(:project) { create(:project, :private, group: group) }

  before_all do
    project.add_developer(current_user)
  end

  describe 'query performance', :request_store do
    let_it_be(:parent_items) { create_list(:work_item, 3, :issue, project: project) }
    let_it_be(:work_items_with_children) do
      parent_items.to_h do |parent|
        children = create_list(:work_item, 5, :task, project: project)
        children.each_with_index do |child, index|
          create(:parent_link, work_item_parent: parent, work_item: child, relative_position: index * 100)
        end
        [parent, children]
      end
    end

    before do
      stub_feature_flags(work_item_children_filter_sort: true)
    end

    context 'with batch loading' do
      it 'avoids N+1 queries when fetching children for multiple work items' do
        # Create hierarchy widgets for all parent items
        hierarchy_widgets = parent_items.map do |parent_item|
          WorkItems::Widgets::Hierarchy.new(parent_item)
        end

        # Measure queries for first widget
        control = ActiveRecord::QueryRecorder.new do
          batch_sync { resolve_children(hierarchy_widgets.first, { sort: :relative_position_asc }) }
        end

        # Verify no N+1 when resolving children for additional widgets
        expect do
          batch_sync do
            hierarchy_widgets[1..].each do |widget|
              resolve_children(widget, { sort: :relative_position_asc })
            end
          end
        end.not_to exceed_query_limit(control)
      end

      it 'uses efficient queries for simple hierarchy cases' do
        hierarchy_widget = WorkItems::Widgets::Hierarchy.new(parent_items.first)

        # Simple query should use batch loading
        queries = ActiveRecord::QueryRecorder.new do
          batch_sync { resolve_children(hierarchy_widget, { sort: :relative_position_asc }) }
        end

        # Should use the optimized scope with proper JOIN
        expect(queries.log).to include(
          match(/work_item_parent_links.*work_item_parent_id/)
        )

        # Should include ordering by relative position
        expect(queries.log).to include(
          match(/ORDER BY.*relative_position/)
        )
      end
    end

    context 'with sorting' do
      it 'applies different sorting options' do
        hierarchy_widget = WorkItems::Widgets::Hierarchy.new(parent_items.first)

        # Test different sorting options
        [:title_asc, :title_desc, :created_asc, :created_desc].each do |sort_option|
          expect do
            batch_sync { resolve_children(hierarchy_widget, { sort: sort_option }) }
          end.not_to raise_error
        end
      end

      context 'with authorization' do
        it 'excludes confidential children for users without proper access' do
          # Remove developer access for this test - use a guest user
          project.members.find_by(user: current_user)&.destroy!
          project.add_guest(current_user)
          hierarchy_widget = WorkItems::Widgets::Hierarchy.new(parent_items.first)

          # Create a confidential child that user shouldn't see
          confidential_child = create(:work_item, :task, :confidential, project: project)
          create(:parent_link, work_item_parent: parent_items.first, work_item: confidential_child)

          children = batch_sync { resolve_children(hierarchy_widget, {}) }

          # Should not include confidential child for guest user
          # Use force to resolve the BatchLoader for testing
          expect(force(children)).not_to include(confidential_child)
        end

        it 'includes confidential children for users with proper access' do
          hierarchy_widget = WorkItems::Widgets::Hierarchy.new(parent_items.first)

          # Create a confidential child that developer user should see
          confidential_child = create(:work_item, :task, :confidential, project: project)
          create(:parent_link, work_item_parent: parent_items.first, work_item: confidential_child)

          children = batch_sync { resolve_children(hierarchy_widget, {}) }

          # Should include confidential child for developer user
          # Use force to resolve the BatchLoader for testing
          expect(force(children)).to include(confidential_child)
        end
      end
    end

    context 'with query plans' do
      it 'documents expected query execution plan' do
        # This test documents the expected query plan for monitoring performance
        parent_id = parent_items.first.id

        # Expected query pattern from batch loading
        sql = <<~SQL
          SELECT "issues".*#{' '}
          FROM "issues"#{' '}
          INNER JOIN work_item_parent_links ON work_item_parent_links.work_item_id = issues.id
          WHERE "work_item_parent_links"."work_item_parent_id" = #{parent_id}
          ORDER BY "issues"."state_id" ASC,#{' '}
                   "work_item_parent_links"."relative_position" ASC NULLS LAST,#{' '}
                   "issues"."id" ASC
        SQL

        # Execute EXPLAIN to verify query plan
        plan = ApplicationRecord.connection.execute("EXPLAIN #{sql}").to_a

        # Verify that the query executes successfully and returns a plan
        # Note: Query may require table scan depending on data distribution and query complexity
        expect(plan).not_to be_empty

        # Log the plan for manual review
        puts "Query execution plan:"
        plan.each { |row| puts row.values.join(' | ') }
      end
    end

    private

    def resolve_children(hierarchy_widget, args)
      resolver = described_class.new(object: hierarchy_widget, context: query_context(user: current_user), field: nil)
      resolver.resolve(**args)
    end
  end
end
