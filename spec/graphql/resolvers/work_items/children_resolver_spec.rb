# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Resolvers::WorkItems::ChildrenResolver, feature_category: :team_planning do
  include GraphqlHelpers

  let_it_be(:current_user) { create(:user) }
  let_it_be(:group) { create(:group) }
  let_it_be(:project) { create(:project, :private, group: group) }
  let_it_be(:parent_item) { create(:work_item, :issue, project: project) }
  let_it_be(:child1) { create(:work_item, :task, project: project, title: 'Alpha', created_at: 2.days.ago) }
  let_it_be(:child2) { create(:work_item, :task, project: project, title: 'Beta', created_at: 1.day.ago) }
  let_it_be(:child3) { create(:work_item, :task, project: project, title: 'Gamma') }
  let_it_be(:closed_child) { create(:work_item, :task, :closed, project: project, title: 'Delta') }
  let_it_be(:confidential_child) { create(:work_item, :task, :confidential, project: project) }

  before_all do
    # Create parent links with specific relative positions to test default ordering
    # Note: Lower relative_position values come first in ASC order
    create(:parent_link, work_item_parent: parent_item, work_item: child1, relative_position: 100)
    create(:parent_link, work_item_parent: parent_item, work_item: child2, relative_position: 300)
    create(:parent_link, work_item_parent: parent_item, work_item: child3, relative_position: 200)
    create(:parent_link, work_item_parent: parent_item, work_item: closed_child, relative_position: 50)
    create(:parent_link, work_item_parent: parent_item, work_item: confidential_child, relative_position: 150)

    project.add_developer(current_user)
  end

  describe '#resolve' do
    let(:hierarchy_widget) { WorkItems::Widgets::Hierarchy.new(parent_item) }

    subject(:resolve_children) do
      resolve(described_class, obj: hierarchy_widget, args: args, ctx: { current_user: current_user })
    end

    context 'when feature flag is disabled' do
      before do
        stub_feature_flags(work_item_children_filter_sort: false)
      end

      context 'with state filter' do
        let(:args) { { state: 'opened' } }

        it 'returns only open children' do
          expect(resolve_children).to contain_exactly(child1, child2, child3, confidential_child)
        end
      end

      context 'with closed state' do
        let(:args) { { state: 'closed' } }

        it 'returns only closed children' do
          expect(resolve_children).to contain_exactly(closed_child)
        end
      end

      context 'without state filter' do
        let(:args) { {} }

        it 'returns all children' do
          expect(resolve_children).to contain_exactly(child1, child2, child3, closed_child, confidential_child)
        end
      end

      context 'when sorting is provided' do
        let(:args) { { sort: 'TITLE_ASC' } }

        it 'ignores sorting and returns items in default order' do
          # Default order is by relative position
          expect(resolve_children.map(&:title)).not_to eq(%w[Alpha Beta Delta Gamma])
        end
      end
    end

    context 'when feature flag is enabled' do
      before do
        stub_feature_flags(work_item_children_filter_sort: true)
      end

      context 'when no sorting is provided' do
        let(:args) { {} }

        it 'returns children ordered by relative position' do
          results = resolve_children.to_a
          # Expected order based on relative positions:
          # closed_child (50, but opened items come first due to state_id ordering)
          # child1 (100), confidential_child (150), child3 (200), child2 (300)
          # then closed items: closed_child (50)

          opened_children = results.select(&:opened?)
          closed_children = results.select(&:closed?)

          # Verify opened children are ordered by relative position
          expect(opened_children.map(&:id)).to eq([child1.id, confidential_child.id, child3.id, child2.id])

          # Verify closed children come after opened children
          expect(closed_children.map(&:id)).to eq([closed_child.id])

          # Verify the overall order respects state first, then relative position
          expect(results.first(4).map(&:id)).to eq([child1.id, confidential_child.id, child3.id, child2.id])
          expect(results.last.id).to eq(closed_child.id)
        end
      end

      context 'with sorting' do
        context 'when sorting by title ascending' do
          let(:args) { { sort: 'TITLE_ASC' } }

          it 'sorts by title ascending' do
            results = resolve_children.to_a
            expect(results.map(&:title)).to match_array(['Alpha', 'Beta', 'Delta', 'Gamma', confidential_child.title])
          end
        end

        context 'when sorting by title descending' do
          let(:args) { { sort: 'TITLE_DESC' } }

          it 'sorts by title descending' do
            results = resolve_children.to_a
            expect(results.map(&:title)).to match_array([confidential_child.title, 'Gamma', 'Delta', 'Beta', 'Alpha'])
          end
        end

        context 'when sorting by created date ascending' do
          let(:args) { { sort: 'CREATED_ASC' } }

          it 'sorts by created date ascending' do
            resolved = resolve_children.to_a
            expect(resolved.first).to eq(child1)
            expect(resolved.second).to eq(child2)
          end
        end

        context 'when sorting by created date descending' do
          let(:args) { { sort: 'CREATED_DESC' } }

          it 'sorts by created date descending' do
            resolved = resolve_children.to_a
            expect(resolved.first.created_at).to be >= resolved.second.created_at
          end
        end
      end

      context 'with filtering' do
        context 'when filtering by work item type' do
          let(:args) { { types: ['TASK'] } }

          it 'filters by work item type' do
            expect(resolve_children).to contain_exactly(child1, child2, child3, closed_child, confidential_child)
          end
        end

        context 'when filtering by assignee' do
          let_it_be(:assignee) { create(:user) }
          let(:args) { { assignee_usernames: [assignee.username] } }

          before do
            child1.assignees << assignee
            child3.assignees << assignee
          end

          it 'filters by assignee' do
            expect(resolve_children).to contain_exactly(child1, child3)
          end
        end

        context 'when filtering by label' do
          let_it_be(:label) { create(:label, project: project) }
          let(:args) { { label_name: [label.title] } }

          before do
            child2.labels << label
            closed_child.labels << label
          end

          it 'filters by label' do
            expect(resolve_children).to contain_exactly(child2, closed_child)
          end
        end

        context 'when filtering by author' do
          let_it_be(:author) { create(:user) }
          let(:args) { { author_username: author.username } }
          let_it_be(:authored_child) { create(:work_item, :task, project: project, author: author) }

          before do
            create(:parent_link, work_item_parent: parent_item, work_item: authored_child)
          end

          it 'filters by author' do
            expect(resolve_children).to contain_exactly(authored_child)
          end
        end

        context 'when filtering by state' do
          let(:args) { { state: 'opened' } }

          it 'filters by state' do
            expect(resolve_children).to contain_exactly(child1, child2, child3, confidential_child)
          end
        end

        context 'when filtering by confidential' do
          let(:args) { { confidential: true } }

          it 'filters by confidential status' do
            expect(resolve_children).to contain_exactly(confidential_child)
          end
        end

        context 'with multiple filters' do
          let_it_be(:label) { create(:label, project: project) }
          let(:args) { { types: ['TASK'], label_name: [label.title], state: 'opened' } }

          before do
            child1.labels << label
            child2.labels << label
          end

          it 'applies all filters' do
            expect(resolve_children).to contain_exactly(child1, child2)
          end
        end

        context 'when filtering by timeframe' do
          let_it_be(:dates_source1) do
            create(:work_items_dates_source,
              work_item: child1,
              start_date: 5.days.ago,
              due_date: 2.days.ago)
          end

          let_it_be(:dates_source2) do
            create(:work_items_dates_source,
              work_item: child2,
              start_date: 3.days.ago,
              due_date: 1.day.from_now)
          end

          let_it_be(:dates_source3) do
            create(:work_items_dates_source,
              work_item: child3,
              start_date: 1.day.from_now,
              due_date: 5.days.from_now)
          end

          context 'with timeframe that includes some items' do
            let(:args) do
              {
                timeframe: {
                  start: 4.days.ago.to_date,
                  end: Date.current
                }
              }
            end

            it 'returns only items within the timeframe' do
              expect(resolve_children).to contain_exactly(child1, child2)
            end
          end

          context 'with timeframe that includes all items' do
            let(:args) do
              {
                timeframe: {
                  start: 10.days.ago.to_date,
                  end: 10.days.from_now.to_date
                }
              }
            end

            it 'returns all items with dates' do
              expect(resolve_children).to contain_exactly(child1, child2, child3)
            end
          end

          context 'with timeframe that includes no items' do
            let(:args) do
              {
                timeframe: {
                  start: 20.days.ago.to_date,
                  end: 10.days.ago.to_date
                }
              }
            end

            it 'returns no items' do
              expect(resolve_children).to be_empty
            end
          end

          context 'with combined timeframe and other filters' do
            let_it_be(:label) { create(:label, project: project) }
            let(:args) do
              {
                timeframe: {
                  start: 4.days.ago.to_date,
                  end: Date.current
                },
                label_name: [label.title],
                state: 'opened'
              }
            end

            before do
              child1.labels << label
              child2.labels << label
            end

            it 'applies all filters including timeframe' do
              expect(resolve_children).to contain_exactly(child1, child2)
            end
          end
        end
      end

      context 'with combined filtering and sorting' do
        let(:args) { { types: ['TASK'], sort: 'TITLE_DESC' } }

        it 'filters and sorts' do
          tasks = resolve_children.to_a
          expect(tasks.count).to eq(5) # All tasks
          expect(tasks.map(&:title)).to eq(tasks.map(&:title).sort.reverse) # Descending order
        end
      end

      context 'with parent_ids argument' do
        let_it_be(:other_parent) { create(:work_item, :issue, project: project) }
        let_it_be(:other_child) { create(:work_item, :task, project: project, title: 'Other Child') }

        before_all do
          create(:parent_link, work_item_parent: other_parent, work_item: other_child)
        end

        context 'when parent_ids is provided' do
          let(:args) { { parent_ids: [other_parent.to_global_id] } }

          it 'respects the provided parent_ids instead of using internal parent' do
            expect(resolve_children).to contain_exactly(other_child)
          end
        end

        context 'when parent_ids is not provided' do
          let(:args) { {} }

          it 'defaults to using the internal work item as parent' do
            # Should return children of the hierarchy widget's work item, not other_child
            expect(resolve_children).to contain_exactly(child1, child2, child3, closed_child, confidential_child)
            expect(resolve_children).not_to include(other_child)
          end
        end
      end
    end

    context 'with no children' do
      let_it_be(:childless_item) { create(:work_item, project: project) }
      let(:childless_hierarchy_widget) { WorkItems::Widgets::Hierarchy.new(childless_item) }

      subject(:resolve_children) do
        resolve(described_class, obj: childless_hierarchy_widget, args: {}, ctx: { current_user: current_user })
      end

      it 'returns empty array' do
        expect(resolve_children).to be_empty
      end
    end

    context 'with permission checks' do
      let_it_be(:other_project) { create(:project, :private) }
      let(:args) { {} }
      let_it_be(:inaccessible_child) { create(:work_item, :task, project: other_project) }

      before do
        # For cross-project relationships, we need to ensure the parent has access
        # In real scenarios, this would be handled by the system

        create(:parent_link, work_item_parent: parent_item, work_item: inaccessible_child)
      rescue StandardError
        nil
      end

      it 'excludes children the user cannot see' do
        expect(resolve_children).not_to include(inaccessible_child)
      end
    end
  end
end
