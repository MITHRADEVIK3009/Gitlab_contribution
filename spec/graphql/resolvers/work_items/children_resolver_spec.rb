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

  describe '#resolve' do
    let_it_be(:child1) { create(:work_item, :task, project: project, title: 'Alpha') }
    let(:hierarchy_widget) { WorkItems::Widgets::Hierarchy.new(parent_work_item) }
    let_it_be(:child2) { create(:work_item, :task, project: project, title: 'Beta') }
    let_it_be(:child3) { create(:work_item, :task, project: project, title: 'Gamma') }

    before_all do
      create(:parent_link, work_item_parent: parent_work_item, work_item: child1, relative_position: 100)
      create(:parent_link, work_item_parent: parent_work_item, work_item: child2, relative_position: 200)
      create(:parent_link, work_item_parent: parent_work_item, work_item: child3, relative_position: 300)
    end

    it 'returns children when no arguments are provided' do
      results = batch_sync { resolve_children(hierarchy_widget, {}) }
      expect(results).to contain_exactly(child1, child2, child3)
    end

    context 'with state filtering' do
      let_it_be(:closed_child) { create(:work_item, :task, :closed, project: project) }

      before_all do
        create(:parent_link, work_item_parent: parent_work_item, work_item: closed_child, relative_position: 400)
      end

      it 'filters by opened state' do
        results = batch_sync { resolve_children(hierarchy_widget, { state: 'opened' }) }
        expect(results).to contain_exactly(child1, child2, child3)
      end

      it 'filters by closed state' do
        results = batch_sync { resolve_children(hierarchy_widget, { state: 'closed' }) }
        expect(results).to contain_exactly(closed_child)
      end
    end

    context 'with sorting' do
      context 'when feature flag is disabled' do
        before do
          stub_feature_flags(work_item_children_filter_sort: false)
        end

        it 'ignores sort parameter' do
          results = batch_sync { resolve_children(hierarchy_widget, { sort: :title_asc }) }
          # Should return in default order (relative position)
          expect(results.pluck(:title)).to eq(%w[Alpha Beta Gamma])
        end
      end

      context 'when feature flag is enabled' do
        before do
          stub_feature_flags(work_item_children_filter_sort: true)
        end

        it 'sorts by title ascending' do
          results = batch_sync { resolve_children(hierarchy_widget, { sort: :title_asc }) }
          expect(results.pluck(:title)).to eq(%w[Alpha Beta Gamma])
        end

        it 'sorts by title descending' do
          results = batch_sync { resolve_children(hierarchy_widget, { sort: :title_desc }) }
          expect(results.pluck(:title)).to eq(%w[Gamma Beta Alpha])
        end

        it 'sorts by relative position (default)' do
          results = batch_sync { resolve_children(hierarchy_widget, { sort: :relative_position_asc }) }
          expect(results.pluck(:title)).to eq(%w[Alpha Beta Gamma])
        end

        it 'defaults to relative_position_asc when no sort provided' do
          results = batch_sync { resolve_children(hierarchy_widget, {}) }
          expect(results.pluck(:title)).to eq(%w[Alpha Beta Gamma])
        end
      end
    end

    context 'with authorization' do
      let_it_be(:confidential_child) { create(:work_item, :task, :confidential, project: project) }

      before_all do
        create(:parent_link, work_item_parent: parent_work_item, work_item: confidential_child)
      end

      context 'when user cannot view confidential work items' do
        before_all do
          # Remove developer access and add guest access for this test
          project.members.find_by(user: current_user)&.destroy!
          project.add_guest(current_user)
        end

        it 'excludes confidential children' do
          results = batch_sync { resolve_children(hierarchy_widget, {}) }
          expect(results).not_to include(confidential_child)
        end
      end

      context 'when user can view confidential work items' do
        before_all do
          project.add_reporter(current_user)
        end

        it 'includes confidential children' do
          results = batch_sync { resolve_children(hierarchy_widget, {}) }
          expect(results).to include(confidential_child)
        end
      end
    end

    context 'when checking performance' do
      it 'avoids N+1 queries when fetching children for multiple work items' do
        # Create additional parent work items to test batching
        parent_items = [parent_work_item] + create_list(:work_item, 2, :issue, project: project)
        # Add children to all parent items
        parent_items.each_with_index do |parent, index|
          create(:work_item, :task, project: project, title: "Child #{index}-1")
            .tap { |child| create(:parent_link, work_item_parent: parent, work_item: child) }
          create(:work_item, :task, project: project, title: "Child #{index}-2")
            .tap { |child| create(:parent_link, work_item_parent: parent, work_item: child) }
        end

        hierarchy_widgets = parent_items.map { |parent| WorkItems::Widgets::Hierarchy.new(parent) }

        # Measure queries for batch resolution
        control = ActiveRecord::QueryRecorder.new do
          batch_sync do
            hierarchy_widgets.each { |widget| resolve_children(widget, {}) }
          end
        end

        # Should use constant number of queries regardless of parent count
        expect(control.count).to be <= 6
      end
    end
  end

  private

  def resolve_children(hierarchy_widget, args)
    resolver = described_class.new(object: hierarchy_widget, context: query_context(user: current_user), field: nil)
    resolver.resolve(**args)
  end
end
