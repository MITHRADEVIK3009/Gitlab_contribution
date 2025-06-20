# frozen_string_literal: true

require 'spec_helper'

RSpec.describe 'Query.workItem.children', feature_category: :team_planning do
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
  let_it_be(:label) { create(:label, project: project) }

  let(:children_widget_fields) do
    # Only add parentheses if there are parameters
    children_args = children_params.present? ? "(#{children_params})" : ""
    <<~GRAPHQL
      children#{children_args} {
        nodes {
          id
          title
          state
          workItemType {
            name
          }
          confidential
          widgets {
            ... on WorkItemWidgetLabels {
              labels {
                nodes {
                  title
                }
              }
            }
            ... on WorkItemWidgetAssignees {
              assignees {
                nodes {
                  username
                }
              }
            }
          }
        }
      }
    GRAPHQL
  end

  let(:query) do
    <<~GRAPHQL
      query {
        workItem(id: "#{parent_item.to_gid}") {
          id
          widgets {
            ... on WorkItemWidgetHierarchy {
              #{children_widget_fields}
            }
          }
        }
      }
    GRAPHQL
  end

  let(:children_params) { '' }
  let(:children_response) { graphql_data_at(:work_item, :widgets).find { |w| w.key?('children') }['children']['nodes'] }

  before_all do
    create(:parent_link, work_item_parent: parent_item, work_item: child1)
    create(:parent_link, work_item_parent: parent_item, work_item: child2)
    create(:parent_link, work_item_parent: parent_item, work_item: child3)
    create(:parent_link, work_item_parent: parent_item, work_item: closed_child)
    create(:parent_link, work_item_parent: parent_item, work_item: confidential_child)

    child2.labels << label
    closed_child.labels << label

    project.add_developer(current_user)
  end

  context 'when user has access' do
    before do
      post_graphql(query, current_user: current_user)
    end

    context 'without any filters' do
      it 'returns all children' do
        expect(children_response.count).to eq(5)
        expect(children_response.pluck('title')).to contain_exactly(
          'Alpha', 'Beta', 'Gamma', 'Delta', confidential_child.title
        )
      end
    end

    context 'when feature flag is enabled' do
      before do
        stub_feature_flags(work_item_children_filter_sort: true)
      end

      context 'with sorting' do
        context 'when sorting by title ascending' do
          let(:children_params) { 'sort: TITLE_ASC' }

          it 'sorts children by title' do
            expect(children_response.pluck('title')).to eq(
              ['Alpha', 'Beta', 'Delta', 'Gamma', confidential_child.title]
            )
          end
        end

        context 'when sorting by title descending' do
          let(:children_params) { 'sort: TITLE_DESC' }

          it 'sorts children by title descending' do
            expect(children_response.pluck('title')).to eq(
              [confidential_child.title, 'Gamma', 'Delta', 'Beta', 'Alpha']
            )
          end
        end

        context 'when sorting by created date' do
          let(:children_params) { 'sort: CREATED_ASC' }

          it 'sorts children by creation date' do
            expect(children_response.pluck('title')).to eq(
              ['Alpha', 'Beta', 'Gamma', 'Delta', confidential_child.title]
            )
          end
        end
      end

      context 'with filtering' do
        context 'when filtering by state' do
          let(:children_params) { 'state: opened' }

          it 'filters by state' do
            expect(children_response.count).to eq(4)
            expect(children_response.pluck('title')).to contain_exactly(
              'Alpha', 'Beta', 'Gamma', confidential_child.title
            )
          end
        end

        context 'when filtering by work item type' do
          let(:children_params) { 'types: [TASK]' }

          it 'filters by type' do
            expect(children_response.count).to eq(5)
            expect(children_response.map { |c| c['workItemType']['name'] }).to all(eq('Task'))
          end
        end

        context 'when filtering by label' do
          let(:children_params) { "labelName: [\"#{label.title}\"]" }

          it 'filters by label' do
            expect(children_response.count).to eq(2)
            expect(children_response.pluck('title')).to contain_exactly('Beta', 'Delta')
          end
        end

        context 'when filtering by confidential status' do
          let(:children_params) { 'confidential: true' }

          it 'filters by confidential' do
            expect(children_response.count).to eq(1)
            expect(children_response.first['confidential']).to be true
          end
        end

        context 'when filtering by assignee' do
          let_it_be(:assignee) { create(:user) }
          let(:children_params) { "assigneeUsernames: [\"#{assignee.username}\"]" }

          before_all do
            project.add_developer(assignee)
            child1.assignees << assignee
            child3.assignees << assignee
          end

          it 'filters by assignee' do
            expect(children_response.count).to eq(2)
            expect(children_response.pluck('title')).to contain_exactly('Alpha', 'Gamma')
          end
        end

        context 'with combined filters and sorting' do
          let(:children_params) { 'types: [TASK], state: opened, sort: TITLE_DESC' }

          it 'applies filters and sorting' do
            expect(children_response.count).to eq(4)
            expect(children_response.first['title']).to eq(confidential_child.title)
            expect(children_response.pluck('title').last).to eq('Alpha')
          end
        end
      end
    end

    context 'when feature flag is disabled' do
      before do
        stub_feature_flags(work_item_children_filter_sort: false)
      end

      context 'with sorting parameter' do
        let(:children_params) { 'sort: TITLE_ASC' }

        it 'ignores sorting and returns in default order' do
          # Should still return all children but not necessarily sorted by title
          expect(children_response.count).to eq(5)
        end
      end

      context 'with filter parameters' do
        let(:children_params) { 'types: [TASK]' }

        it 'ignores filters except state' do
          # Should still return all children
          expect(children_response.count).to eq(5)
        end
      end

      context 'with state filter' do
        let(:children_params) { 'state: opened' }

        it 'respects state filter in legacy mode' do
          expect(children_response.count).to eq(4)
          expect(children_response.pluck('state')).to all(eq('OPEN'))
        end
      end
    end
  end

  context 'when user lacks access' do
    let_it_be(:other_user) { create(:user) }

    before do
      post_graphql(query, current_user: other_user)
    end

    it 'returns null' do
      expect(graphql_data_at(:work_item)).to be_nil
    end
  end
end
