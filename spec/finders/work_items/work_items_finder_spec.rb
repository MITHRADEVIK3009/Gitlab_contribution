# frozen_string_literal: true

require 'spec_helper'

RSpec.describe WorkItems::WorkItemsFinder, feature_category: :team_planning do
  include_context 'Issues or WorkItems Finder context', :work_item

  it_behaves_like 'issues or work items finder', :work_item, '{Issues|WorkItems}Finder#execute context'

  context 'with group parameter' do
    include_context '{Issues|WorkItems}Finder#execute context', :work_item

    it_behaves_like 'work items finder group parameter', expect_group_items: false
  end

  context 'with start and end date filtering' do
    include_context '{Issues|WorkItems}Finder#execute context', :work_item

    let_it_be(:work_item1) { create(:work_item, :issue, project: project1) }
    let_it_be(:work_item2) { create(:work_item, :issue, project: project1) }

    let(:scope) { 'all' }
    let(:params) { { start_date: '2020-08-12', end_date: '2020-08-14', project_id: project1.id } }

    before do
      group.add_developer(user)
    end

    it 'does not return work items without a dates source' do
      expect(items).to be_empty
    end

    context 'when work item start and due dates are both present' do
      let_it_be(:date_source1) do
        create(:work_items_dates_source, work_item: work_item1, start_date: '2020-08-13', due_date: '2020-08-15')
      end

      let_it_be(:date_source2) do
        create(:work_items_dates_source, work_item: work_item2, start_date: '2020-08-16', due_date: '2020-08-20')
      end

      it 'returns only work items within timeframe' do
        expect(items).to contain_exactly(work_item1)
      end
    end

    context 'when only start date or due date is present' do
      let_it_be(:date_source_only_start) do
        create(:work_items_dates_source, work_item: work_item1, start_date: '2020-08-12', due_date: nil)
      end

      let_it_be(:date_source_only_due) do
        create(:work_items_dates_source, work_item: work_item2, start_date: nil, due_date: '2020-08-14')
      end

      it 'returns only work items within timeframe' do
        expect(items).to contain_exactly(work_item1, work_item2)
      end
    end
  end

  context 'when using work_item_parent_ids filter' do
    include_context '{Issues|WorkItems}Finder#execute context', :work_item

    let(:scope) { 'all' }

    context 'when user has access to child item' do
      let_it_be(:child_item1) { create(:work_item, project: project1) }
      let_it_be(:parent_item1) { create(:work_item, :epic, project: project1) }

      let(:params) { { work_item_parent_ids: [parent_item1.id] } }

      before do
        create(:parent_link, work_item_parent: parent_item1, work_item: child_item1)
      end

      it 'returns corresponding child work items' do
        expect(items).to contain_exactly(child_item1)
      end
    end

    context 'when filtering by parent item from different project' do
      let_it_be(:another_project) { create(:project) }
      let_it_be(:child_item2) { create(:work_item, project: project1) }
      let_it_be(:parent_item2) { create(:work_item, :epic, project: another_project) }

      let(:params) { { work_item_parent_ids: [parent_item2.id] } }

      before do
        create(:parent_link, work_item_parent: parent_item2, work_item: child_item2)
      end

      it 'returns corresponding child work items' do
        expect(items).to contain_exactly(child_item2)
      end
    end

    context 'when filtering by multiple parent items' do
      let_it_be(:child_item3) { create(:work_item, project: project1) }
      let_it_be(:child_item4) { create(:work_item, project: project1) }

      let_it_be(:parent_item3) { create(:work_item, :epic, project: project1) }
      let_it_be(:parent_item4) { create(:work_item, :epic, project: project1) }

      let(:params) { { work_item_parent_ids: [parent_item3.id, parent_item4.id] } }

      before do
        create(:parent_link, work_item_parent: parent_item3, work_item: child_item3)
        create(:parent_link, work_item_parent: parent_item4, work_item: child_item4)
      end

      it 'returns corresponding child work items' do
        expect(items).to contain_exactly(child_item3, child_item4)
      end
    end

    context 'when user does not have access to child items' do
      let_it_be(:confidential_work_item) { create(:work_item, confidential: true, project: project1) }
      let_it_be(:parent_item5) { create(:work_item, :epic, confidential: true, project: project1) }

      let(:search_user) { user2 }
      let(:params) { { work_item_parent_ids: [parent_item5.id] } }

      before do
        create(:parent_link, work_item_parent: parent_item5, work_item: confidential_work_item)
      end

      it 'does not return those items' do
        expect(items).to be_empty
      end
    end

    context 'when user does not have access to child and parent items' do
      let_it_be(:private_project) { create(:project, :private) }
      let_it_be(:private_work_item) { create(:work_item, project: private_project) }
      let_it_be(:private_parent_item) { create(:work_item, :epic, project: private_project) }

      let(:search_user) { user2 }
      let(:params) { { work_item_parent_ids: [private_parent_item.id] } }

      before do
        create(:parent_link, work_item_parent: private_parent_item, work_item: private_work_item)
      end

      it 'does not return those items' do
        expect(items).to be_empty
      end
    end
  end

  describe '#by_work_item_parent_ids' do
    include_context '{Issues|WorkItems}Finder#execute context', :work_item

    let(:finder) { described_class.new(user, params) }
    let(:params) { { work_item_parent_ids: [parent_item.id] } }

    let_it_be(:parent_item) { create(:work_item, project: project1) }
    let_it_be(:child1) { create(:work_item, :task, project: project1, title: 'Child 1') }
    let_it_be(:child2) { create(:work_item, :task, project: project1, title: 'Child 2') }
    let_it_be(:unrelated_item) { create(:work_item, :task, project: project1, title: 'Unrelated') }

    before_all do
      create(:parent_link, work_item_parent: parent_item, work_item: child1)
      create(:parent_link, work_item_parent: parent_item, work_item: child2)
    end

    subject(:items) { finder.execute }

    context 'when filtering by parent work item' do
      it 'returns only children of the specified parent' do
        expect(items).to contain_exactly(child1, child2)
        expect(items).not_to include(unrelated_item)
      end

      context 'with additional filters' do
        let_it_be(:label) { create(:label, project: project1) }
        let(:params) { { work_item_parent_ids: [parent_item.id], label_name: [label.title] } }

        before do
          child1.labels << label
        end

        it 'applies all filters' do
          expect(items).to contain_exactly(child1)
        end
      end

      context 'with sorting' do
        let(:params) { { work_item_parent_ids: [parent_item.id], sort: 'title_asc' } }

        it 'sorts the children' do
          expect(items.pluck(:title)).to match_array(['Child 1', 'Child 2'])
        end
      end

      context 'with state filtering' do
        let_it_be(:closed_child) { create(:work_item, :task, :closed, project: project1, title: 'Closed Child') }
        let(:params) { { work_item_parent_ids: [parent_item.id], state: 'opened' } }

        before_all do
          create(:parent_link, work_item_parent: parent_item, work_item: closed_child)
        end

        it 'filters by state' do
          expect(items).to contain_exactly(child1, child2)
          expect(items).not_to include(closed_child)
        end
      end
    end

    context 'when parent_work_item_id is not provided' do
      let(:params) { {} }

      it 'returns all work items' do
        expect(items).to include(parent_item, child1, child2, unrelated_item)
      end
    end

    context 'with cross-project parent-child relationships' do
      let_it_be(:other_project) { create(:project) }
      let_it_be(:cross_project_child) { create(:work_item, :task, project: other_project) }

      before_all do
        other_project.add_developer(user)
        create(:parent_link, work_item_parent: parent_item, work_item: cross_project_child)
      end

      it 'includes children from other projects if user has access' do
        expect(items).to include(cross_project_child)
      end

      context 'when filtering by project' do
        let(:params) { { work_item_parent_ids: [parent_item.id], project_id: project1.id } }

        it 'respects project filter' do
          expect(items).to contain_exactly(child1, child2)
          expect(items).not_to include(cross_project_child)
        end
      end

      context 'when user does not have access to cross-project child' do
        before do
          other_project.project_members.find_by(user: user)&.destroy!
        end

        it 'excludes children from projects without access' do
          expect(items).to contain_exactly(child1, child2)
          expect(items).not_to include(cross_project_child)
        end
      end
    end
  end
end
