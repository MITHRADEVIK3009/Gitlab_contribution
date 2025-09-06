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

  describe 'simplified approach with feature flag safety' do
    let_it_be(:child1) { create(:work_item, :task, project: project, title: 'Alpha', created_at: 3.days.ago) }
    let_it_be(:child2) { create(:work_item, :task, project: project, title: 'Beta', created_at: 2.days.ago) }
    let_it_be(:child3) { create(:work_item, :task, project: project, title: 'Gamma', created_at: 1.day.ago) }
    let_it_be(:closed_child) { create(:work_item, :task, :closed, project: project, title: 'Delta') }

    let(:hierarchy_widget) { WorkItems::Widgets::Hierarchy.new(parent_work_item) }

    context 'when parent is an epic' do
      let_it_be(:group) { create(:group, :private) }
      let_it_be(:project) { create(:project, :private, group: group) }
      let_it_be(:parent_epic) { create(:work_item, :epic, namespace: group) }
      let_it_be(:epic_child) { create(:work_item, :epic, namespace: group, title: 'Epic Child') }
      let_it_be(:issue_child) { create(:work_item, :issue, project: project, title: 'Issue Child') }
      let_it_be(:conf_epic_child) { create(:work_item, :epic, :confidential, namespace: group, title: 'Conf Epic') }
      let_it_be(:conf_issue_child) { create(:work_item, :issue, :confidential, project: project, title: 'Conf Issue') }
      let_it_be(:closed_epic_child) { create(:work_item, :epic, :closed, namespace: group, title: 'Closed Epic') }
      let_it_be(:closed_issue_child) { create(:work_item, :issue, :closed, project: project, title: 'Closed Issue') }
      let_it_be(:conf_closed_epic_child) do
        create(:work_item, :epic, :confidential, :closed, namespace: group, title: 'Conf Closed Epic')
      end

      let_it_be(:conf_closed_issue_child) do
        create(:work_item, :issue, :confidential, :closed, project: project,
          title: 'Conf Closed Issue')
      end

      let(:hierarchy_widget) { WorkItems::Widgets::Hierarchy.new(parent_epic) }

      before_all do
        group.add_developer(current_user)
        create(:parent_link, work_item_parent: parent_epic, work_item: epic_child)
        create(:parent_link, work_item_parent: parent_epic, work_item: issue_child)
        create(:parent_link, work_item_parent: parent_epic, work_item: conf_epic_child)
        create(:parent_link, work_item_parent: parent_epic, work_item: conf_issue_child)
        create(:parent_link, work_item_parent: parent_epic, work_item: closed_epic_child)
        create(:parent_link, work_item_parent: parent_epic, work_item: closed_issue_child)
        create(:parent_link, work_item_parent: parent_epic, work_item: conf_closed_epic_child)
        create(:parent_link, work_item_parent: parent_epic, work_item: conf_closed_issue_child)
      end

      before do
        stub_feature_flags(create_group_level_work_items: true)
        stub_licensed_features(epics: true)
      end

      it 'returns children of all types' do
        results = resolve_children(hierarchy_widget, { sort: :title_asc })

        expect(results).to include(epic_child, issue_child)
      end

      context 'when handling confidential children visibility' do
        before do
          stub_feature_flags(create_group_level_work_items: true)
          stub_licensed_features(epics: true)
        end

        it 'excludes confidential children for guest on group and project' do
          group.members.find_by(user: current_user)&.destroy!
          project.members.find_by(user: current_user)&.destroy!
          group.add_guest(current_user)
          project.add_guest(current_user)

          results = resolve_children(hierarchy_widget, { sort: :title_asc })

          expect(results).not_to include(conf_epic_child)
          expect(results).not_to include(conf_issue_child)
          expect(results).to include(epic_child, issue_child)
        end

        it 'includes confidential children for reporter on group and project' do
          group.add_reporter(current_user)
          project.add_reporter(current_user)

          results = resolve_children(hierarchy_widget, { sort: :title_asc })

          expect(results).to include(conf_epic_child)
          expect(results).to include(conf_issue_child)
        end
      end

      context 'when filtering by state for group parent' do
        before do
          stub_feature_flags(create_group_level_work_items: true)
          stub_licensed_features(epics: true)
        end

        it 'returns only opened children for reporter, including confidential' do
          group.members.find_by(user: current_user)&.destroy!
          project.members.find_by(user: current_user)&.destroy!
          group.add_reporter(current_user)
          project.add_reporter(current_user)

          results = resolve_children(hierarchy_widget, { sort: :title_asc, state: 'opened' })

          expect(results).to include(epic_child, issue_child, conf_epic_child, conf_issue_child)
          expect(results).not_to include(closed_epic_child, closed_issue_child, conf_closed_epic_child,
            conf_closed_issue_child)
        end

        it 'returns only closed children for reporter, including confidential' do
          group.members.find_by(user: current_user)&.destroy!
          project.members.find_by(user: current_user)&.destroy!
          group.add_reporter(current_user)
          project.add_reporter(current_user)

          results = resolve_children(hierarchy_widget, { sort: :title_asc, state: 'closed' })

          expect(results).to include(closed_epic_child, closed_issue_child, conf_closed_epic_child,
            conf_closed_issue_child)
          expect(results).not_to include(epic_child, issue_child, conf_epic_child, conf_issue_child)
        end

        it 'excludes confidential children for guest when filtering opened' do
          group.members.find_by(user: current_user)&.destroy!
          project.members.find_by(user: current_user)&.destroy!
          group.add_guest(current_user)
          project.add_guest(current_user)

          results = resolve_children(hierarchy_widget, { sort: :title_asc, state: 'opened' })

          expect(results).to include(epic_child, issue_child)
          expect(results).not_to include(conf_epic_child, conf_issue_child, closed_epic_child, closed_issue_child,
            conf_closed_epic_child, conf_closed_issue_child)
        end

        it 'excludes confidential children for guest when filtering closed' do
          group.members.find_by(user: current_user)&.destroy!
          project.members.find_by(user: current_user)&.destroy!
          group.add_guest(current_user)
          project.add_guest(current_user)

          results = resolve_children(hierarchy_widget, { sort: :title_asc, state: 'closed' })

          expect(results).to include(closed_epic_child, closed_issue_child)
          expect(results).not_to include(conf_closed_epic_child, conf_closed_issue_child, epic_child, issue_child,
            conf_epic_child, conf_issue_child)
        end
      end

      context 'when checking performance with group context' do
        before_all do
          group.add_reporter(current_user)
          project.add_reporter(current_user)
        end

        before do
          stub_feature_flags(create_group_level_work_items: true)
          stub_licensed_features(epics: true)
        end

        it 'uses index on parent links and avoids seq scan on that table', :request_store do
          queries = ActiveRecord::QueryRecorder.new do
            resolve_children(hierarchy_widget, { sort: :title_asc })
          end

          main_work_items_queries = queries.log.select do |query|
            query.include?('SELECT') && query.include?('"issues"') && query.include?('work_item_parent_links')
          end

          expect(main_work_items_queries).not_to be_empty,
            "Expected at least one main work items query. Total queries: #{queries.log.size}"

          main_work_items_queries.each do |sql|
            cleaned_sql = sql.gsub(%r{/\*.*?\*/}, '').strip
            next if cleaned_sql.empty?

            begin
              explain_result = ApplicationRecord.connection.execute("EXPLAIN #{cleaned_sql}")
              query_plan = explain_result.to_a.pluck('QUERY PLAN').join(' ')

              expect(query_plan).to match(/Index (Only )?Scan .* on work_item_parent_links/i),
                "Expected index scan on parent links. Query: #{cleaned_sql}, Plan: #{query_plan}"
              expect(query_plan).not_to match(/Seq Scan on work_item_parent_links/i),
                "Should not seq scan parent links. Query: #{cleaned_sql}, Plan: #{query_plan}"
            rescue ActiveRecord::StatementInvalid
              # ignore malformed queries
            end
          end
        end
      end
    end

    before_all do
      create(:parent_link, work_item_parent: parent_work_item, work_item: child1, relative_position: 100)
      create(:parent_link, work_item_parent: parent_work_item, work_item: child2, relative_position: 200)
      create(:parent_link, work_item_parent: parent_work_item, work_item: child3, relative_position: 300)
      create(:parent_link, work_item_parent: parent_work_item, work_item: closed_child, relative_position: 400)
    end

    context 'when feature flag is enabled (default - uses WorkItemsFinder for all sorting)' do
      before do
        stub_feature_flags(work_item_children_filter_sort: true)
      end

      context 'with all sorting options using WorkItemsFinder' do
        it 'handles relative_position_asc (default)' do
          results = resolve_children(hierarchy_widget, { sort: :relative_position_asc })

          # WorkItemsFinder is synchronous - should not return BatchLoader
          expect(results).not_to be_a(BatchLoader)
          expect(results.map(&:title)).to eq(%w[Alpha Beta Gamma Delta])
        end

        it 'handles no sort parameter (defaults to relative_position_asc)' do
          results = resolve_children(hierarchy_widget, {})

          # WorkItemsFinder is synchronous - should not return BatchLoader
          expect(results).not_to be_a(BatchLoader)
          expect(results).to contain_exactly(child1, child2, child3, closed_child)
        end

        it 'handles title_asc' do
          results = resolve_children(hierarchy_widget, { sort: :title_asc })

          # WorkItemsFinder is synchronous - should not return BatchLoader
          expect(results).not_to be_a(BatchLoader)
          expect(results.map(&:title)).to eq(%w[Alpha Beta Delta Gamma])
        end

        it 'handles title_desc' do
          results = resolve_children(hierarchy_widget, { sort: :title_desc })

          # WorkItemsFinder is synchronous - should not return BatchLoader
          expect(results).not_to be_a(BatchLoader)
          expect(results.map(&:title)).to eq(%w[Gamma Delta Beta Alpha])
        end

        it 'handles created_asc' do
          results = resolve_children(hierarchy_widget, { sort: :created_asc })

          # WorkItemsFinder is synchronous - should not return BatchLoader
          expect(results).not_to be_a(BatchLoader)
          expect(results.map(&:title)).to eq(%w[Alpha Beta Gamma Delta])
        end

        it 'handles created_desc' do
          results = resolve_children(hierarchy_widget, { sort: :created_desc })

          # WorkItemsFinder is synchronous - should not return BatchLoader
          expect(results).not_to be_a(BatchLoader)
          # Delta (closed_child) was created most recently among the 4
          expect(results.first.title).to eq('Delta')
        end
      end

      context 'with state filtering using WorkItemsFinder' do
        it 'filters opened work items' do
          results = resolve_children(hierarchy_widget, { sort: :title_asc, state: 'opened' })

          # WorkItemsFinder is synchronous - should not return BatchLoader
          expect(results).not_to be_a(BatchLoader)
          expect(results.map(&:title)).to eq(%w[Alpha Beta Gamma])
          expect(results).not_to include(closed_child)
        end

        it 'filters closed work items' do
          results = resolve_children(hierarchy_widget, { sort: :relative_position_asc, state: 'closed' })

          # WorkItemsFinder is synchronous - should not return BatchLoader
          expect(results).not_to be_a(BatchLoader)
          expect(results).to contain_exactly(closed_child)
        end
      end

      context 'with performance characteristics' do
        it 'avoids N+1 queries with WorkItemsFinder approach' do
          # Control: test with single parent
          control_queries = ActiveRecord::QueryRecorder.new do
            resolve_children(hierarchy_widget, { sort: :title_asc })
          end

          # Test: Add additional parent work items to test for N+1
          parent_items = create_list(:work_item, 2, :issue, project: project)
          parent_items.each_with_index do |parent, index|
            child = create(:work_item, :task, project: project, title: "Child #{index}")
            create(:parent_link, work_item_parent: parent, work_item: child)
          end

          test_hierarchy_widgets = parent_items.map { |parent| WorkItems::Widgets::Hierarchy.new(parent) }

          # Test: measure queries for multiple parents
          test_queries = ActiveRecord::QueryRecorder.new do
            test_hierarchy_widgets.each { |widget| resolve_children(widget, { sort: :title_asc }) }
          end

          # The WorkItemsFinder approach should not exhibit N+1 behavior
          # Allow some margin for additional setup queries but ensure it doesn't scale linearly
          expect(test_queries.count).to be <= (control_queries.count + 5)
        end

        it 'uses WorkItemsFinder for all operations' do
          expect_next_instance_of(::WorkItems::WorkItemsFinder) do |instance|
            expect(instance).to receive(:execute).and_call_original
          end

          results = resolve_children(hierarchy_widget, { sort: :title_asc })

          expect(results).not_to be_a(BatchLoader)
          expect(results).not_to be_empty
        end

        it 'uses index on parent links and avoids seq scan on that table', :request_store do
          # Use ActiveRecord::QueryRecorder to capture all queries
          queries = ActiveRecord::QueryRecorder.new do
            resolve_children(hierarchy_widget, { sort: :title_asc })
          end

          # Find the main work items query
          main_work_items_queries = queries.log.select do |query|
            query.include?('SELECT') &&
              query.include?('"issues"') &&
              query.include?('work_item_parent_links')
          end

          expect(main_work_items_queries).not_to be_empty,
            "Expected at least one main work items query. Total queries: #{queries.log.size}"

          # Analyze query plans for proper parent_links index usage
          main_work_items_queries.each do |sql|
            cleaned_sql = sql.gsub(%r{/\*.*?\*/}, '').strip
            next if cleaned_sql.empty?

            begin
              explain_result = ApplicationRecord.connection.execute("EXPLAIN #{cleaned_sql}")
              query_plan = explain_result.to_a.pluck('QUERY PLAN').join(' ')

              expect(query_plan).to match(/Index (Only )?Scan .* on work_item_parent_links/i),
                "Expected index scan on parent links. Query: #{cleaned_sql}, Plan: #{query_plan}"
              expect(query_plan).not_to match(/Seq Scan on work_item_parent_links/i),
                "Should not seq scan parent links. Query: #{cleaned_sql}, Plan: #{query_plan}"
            rescue ActiveRecord::StatementInvalid => e
              Rails.logger.debug "Skipping malformed query for EXPLAIN: #{cleaned_sql}, Error: #{e.message}"
            end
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
            project.members.find_by(user: current_user)&.destroy!
            project.add_guest(current_user)
          end

          it 'excludes confidential children' do
            results = resolve_children(hierarchy_widget, { sort: :title_asc })

            expect(results).not_to be_a(BatchLoader)
            expect(results).not_to include(confidential_child)
          end
        end

        context 'when user can view confidential work items' do
          before_all do
            project.add_reporter(current_user)
          end

          it 'includes confidential children' do
            results = resolve_children(hierarchy_widget, { sort: :title_asc })

            expect(results).not_to be_a(BatchLoader)
            expect(results).to include(confidential_child)
          end
        end
      end

      context 'with edge cases' do
        it 'handles empty parent work item' do
          empty_parent = create(:work_item, :issue, project: project)
          empty_hierarchy = WorkItems::Widgets::Hierarchy.new(empty_parent)

          results = resolve_children(empty_hierarchy, { sort: :title_asc })

          expect(results).not_to be_a(BatchLoader)
          expect(results).to be_empty
        end

        it 'handles invalid state values gracefully' do
          results = resolve_children(hierarchy_widget, { sort: :title_asc, state: 'invalid_state' })

          expect(results).not_to be_a(BatchLoader)
          expect(results).to contain_exactly(child1, child2, child3, closed_child)
        end

        it 'handles nil work item object' do
          nil_hierarchy = WorkItems::Widgets::Hierarchy.new(nil)

          results = resolve_children(nil_hierarchy, { sort: :title_asc })

          expect(results).not_to be_a(BatchLoader)
          expect(results).to eq(WorkItem.none)
        end
      end
    end

    context 'when feature flag is disabled (rollback safety - uses legacy BatchLoader)' do
      before do
        stub_feature_flags(work_item_children_filter_sort: false)
      end

      it 'uses legacy approach and ignores sort parameters' do
        # Legacy approach uses BatchLoader which requires batch_sync
        results = batch_sync { resolve_children(hierarchy_widget, { sort: :title_asc }) }

        # Should return in relative position order regardless of sort parameter
        expect(results.map(&:title)).to eq(%w[Alpha Beta Gamma Delta])
      end

      it 'handles state filtering with legacy approach' do
        # Legacy approach uses BatchLoader which requires batch_sync
        results = batch_sync { resolve_children(hierarchy_widget, { sort: :title_desc, state: 'closed' }) }

        expect(results).to contain_exactly(closed_child)
      end

      it 'returns all children when no parameters provided' do
        # Legacy approach uses BatchLoader which requires batch_sync
        results = batch_sync { resolve_children(hierarchy_widget, {}) }

        expect(results).to contain_exactly(child1, child2, child3, closed_child)
      end
    end
  end

  private

  def resolve_children(hierarchy_widget, args)
    resolver = described_class.new(object: hierarchy_widget, context: query_context(user: current_user), field: nil)
    resolver.resolve(**args)
  end
end
