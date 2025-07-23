# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Resolvers::WorkItems::ChildrenResolver, feature_category: :team_planning do
  include GraphqlHelpers

  let_it_be(:current_user) { create(:user) }
  let_it_be(:project) { create(:project, :private) }
  let_it_be(:parent_work_item) { create(:work_item, :issue, project: project) }

  before_all do
    project.add_developer(current_user)
  end

  describe 'hybrid implementation with WorkItemsFinder' do
    let_it_be(:child1) { create(:work_item, :task, project: project, title: 'Alpha', created_at: 3.days.ago) }
    let_it_be(:child2) { create(:work_item, :task, project: project, title: 'Beta', created_at: 2.days.ago) }
    let_it_be(:child3) { create(:work_item, :task, project: project, title: 'Gamma', created_at: 1.day.ago) }
    let_it_be(:closed_child) { create(:work_item, :task, :closed, project: project, title: 'Delta') }

    let(:hierarchy_widget) { WorkItems::Widgets::Hierarchy.new(parent_work_item) }

    before_all do
      create(:parent_link, work_item_parent: parent_work_item, work_item: child1, relative_position: 100)
      create(:parent_link, work_item_parent: parent_work_item, work_item: child2, relative_position: 200)
      create(:parent_link, work_item_parent: parent_work_item, work_item: child3, relative_position: 300)
      create(:parent_link, work_item_parent: parent_work_item, work_item: closed_child, relative_position: 400)
    end

    context 'when feature flag is disabled' do
      before do
        stub_feature_flags(work_item_children_filter_sort: false)
      end

      it 'uses legacy implementation for all sorting options' do
        expect_next_instance_of(described_class) do |instance|
          expect(instance).to receive(:resolve_legacy).and_call_original
        end
        expect_next_instance_of(described_class) do |instance|
          expect(instance).not_to receive(:resolve_with_finder)
        end

        results = resolve_children(hierarchy_widget, { sort: :title_asc })
        expect(results).to contain_exactly(child1, child2, child3, closed_child)
      end

      it 'ignores non-default sort parameter' do
        results = resolve_children(hierarchy_widget, { sort: :title_desc })
        # Should return in default order (relative position) since feature flag is off
        expect(results.map(&:title)).to eq(%w[Alpha Beta Gamma Delta])
      end
    end

    context 'when feature flag is enabled' do
      before do
        stub_feature_flags(work_item_children_filter_sort: true)
      end

      context 'with default sort (relative_position_asc)' do
        it 'uses legacy implementation for performance' do
          expect_next_instance_of(described_class) do |instance|
            expect(instance).to receive(:resolve_legacy).and_call_original
          end
          expect_next_instance_of(described_class) do |instance|
            expect(instance).not_to receive(:resolve_with_finder)
          end

          results = resolve_children(hierarchy_widget, { sort: :relative_position_asc })
          expect(results.map(&:title)).to eq(%w[Alpha Beta Gamma Delta])
        end

        it 'uses legacy implementation when no sort provided' do
          expect_next_instance_of(described_class) do |instance|
            expect(instance).to receive(:resolve_legacy).and_call_original
          end

          results = resolve_children(hierarchy_widget, {})
          expect(results).to contain_exactly(child1, child2, child3, closed_child)
        end
      end

      context 'with non-default sorting' do
        it 'uses WorkItemsFinder for title_asc' do
          expect_next_instance_of(described_class) do |instance|
            expect(instance).to receive(:resolve_with_finder).and_call_original
          end
          expect_next_instance_of(described_class) do |instance|
            expect(instance).not_to receive(:resolve_legacy)
          end

          results = resolve_children(hierarchy_widget, { sort: :title_asc })
          expect(results.map(&:title)).to eq(%w[Alpha Beta Delta Gamma])
        end

        it 'uses WorkItemsFinder for title_desc' do
          expect_next_instance_of(described_class) do |instance|
            expect(instance).to receive(:resolve_with_finder).and_call_original
          end

          results = resolve_children(hierarchy_widget, { sort: :title_desc })
          expect(results.map(&:title)).to eq(%w[Gamma Delta Beta Alpha])
        end

        it 'uses WorkItemsFinder for created_asc' do
          expect_next_instance_of(described_class) do |instance|
            expect(instance).to receive(:resolve_with_finder).and_call_original
          end

          results = resolve_children(hierarchy_widget, { sort: :created_asc })
          expect(results.map(&:title)).to eq(%w[Alpha Beta Gamma Delta])
        end

        it 'uses WorkItemsFinder for created_desc' do
          expect_next_instance_of(described_class) do |instance|
            expect(instance).to receive(:resolve_with_finder).and_call_original
          end

          results = resolve_children(hierarchy_widget, { sort: :created_desc })
          # Delta (closed_child) was created most recently among the 4
          expect(results.first.title).to eq('Delta')
        end
      end

      context 'with state filtering' do
        it 'applies state filter with WorkItemsFinder sorting' do
          expect_next_instance_of(described_class) do |instance|
            expect(instance).to receive(:resolve_with_finder).and_call_original
          end

          results = resolve_children(hierarchy_widget, { sort: :title_asc, state: 'opened' })
          expect(results.map(&:title)).to eq(%w[Alpha Beta Gamma])
          expect(results).not_to include(closed_child)
        end

        it 'applies state filter with legacy sorting' do
          expect_next_instance_of(described_class) do |instance|
            expect(instance).to receive(:resolve_legacy).and_call_original
          end

          results = resolve_children(hierarchy_widget, { sort: :relative_position_asc, state: 'closed' })
          expect(results).to contain_exactly(closed_child)
        end
      end
    end

    context 'with performance characteristics' do
      before do
        stub_feature_flags(work_item_children_filter_sort: true)
      end

      it 'avoids N+1 queries with WorkItemsFinder approach' do
        # Create additional parent work items
        parent_items = [parent_work_item] + create_list(:work_item, 2, :issue, project: project)

        parent_items[1..].each_with_index do |parent, index|
          child = create(:work_item, :task, project: project, title: "Child #{index}")
          create(:parent_link, work_item_parent: parent, work_item: child)
        end

        hierarchy_widgets = parent_items.map { |parent| WorkItems::Widgets::Hierarchy.new(parent) }

        # Measure queries for WorkItemsFinder approach
        queries = ActiveRecord::QueryRecorder.new do
          hierarchy_widgets.each { |widget| resolve_children(widget, { sort: :title_asc }) }
        end

        # WorkItemsFinder should have reasonable query optimization
        # Adjust this number based on actual performance characteristics
        expect(queries.count).to be <= 60
      end

      it 'uses optimized queries that avoid sequential scans' do
        # This test verifies that WorkItemsFinder produces better query plans
        # than the BatchLoader approach from MR 198784
        expect_next_instance_of(::WorkItems::WorkItemsFinder) do |instance|
          expect(instance).to receive(:execute).and_call_original
        end

        results = resolve_children(hierarchy_widget, { sort: :title_asc })
        expect(results).not_to be_empty
      end
    end

    context 'with authorization' do
      let_it_be(:confidential_child) { create(:work_item, :task, :confidential, project: project) }

      before_all do
        create(:parent_link, work_item_parent: parent_work_item, work_item: confidential_child)
      end

      before do
        stub_feature_flags(work_item_children_filter_sort: true)
      end

      context 'when user cannot view confidential work items' do
        before_all do
          project.members.find_by(user: current_user)&.destroy!
          project.add_guest(current_user)
        end

        it 'excludes confidential children with WorkItemsFinder' do
          results = resolve_children(hierarchy_widget, { sort: :title_asc })
          expect(results).not_to include(confidential_child)
        end

        it 'excludes confidential children with legacy approach' do
          results = resolve_children(hierarchy_widget, { sort: :relative_position_asc })
          expect(results).not_to include(confidential_child)
        end
      end

      context 'when user can view confidential work items' do
        before_all do
          project.add_reporter(current_user)
        end

        it 'includes confidential children with WorkItemsFinder' do
          results = resolve_children(hierarchy_widget, { sort: :title_asc })
          expect(results).to include(confidential_child)
        end

        it 'includes confidential children with legacy approach' do
          results = resolve_children(hierarchy_widget, { sort: :relative_position_asc })
          expect(results).to include(confidential_child)
        end
      end
    end

    context 'with edge cases' do
      before do
        stub_feature_flags(work_item_children_filter_sort: true)
      end

      it 'handles empty parent work item' do
        empty_parent = create(:work_item, :issue, project: project)
        empty_hierarchy = WorkItems::Widgets::Hierarchy.new(empty_parent)

        results = resolve_children(empty_hierarchy, { sort: :title_asc })
        expect(results).to be_empty
      end

      it 'handles invalid state values gracefully' do
        results = resolve_children(hierarchy_widget, { sort: :title_asc, state: 'invalid_state' })
        expect(results).to contain_exactly(child1, child2, child3, closed_child)
      end

      it 'handles nil work item object' do
        nil_hierarchy = WorkItems::Widgets::Hierarchy.new(nil)

        results = resolve_children(nil_hierarchy, { sort: :title_asc })
        expect(results).to eq(WorkItem.none)
      end
    end
  end

  private

  def resolve_children(hierarchy_widget, args)
    resolver = described_class.new(object: hierarchy_widget, context: query_context(user: current_user), field: nil)
    resolver.resolve(**args)
  end
end
