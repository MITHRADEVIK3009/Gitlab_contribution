# frozen_string_literal: true

require 'spec_helper'
require_migration!

RSpec.describe DeleteDuplicateIssuableResourceLinks, feature_category: :database do
  let(:migration) { described_class.new }

  let(:projects) { table(:projects) }
  let(:namespaces) { table(:namespaces) }
  let(:issues) { table(:issues) }
  let(:issue_base_type_enum_value) { 0 }
  let(:issue_type) { table(:work_item_types).find_by!(namespace_id: nil, base_type: issue_base_type_enum_value) }
  let(:issuable_resource_links) { table(:issuable_resource_links) }

  let(:namespace) { namespaces.create!(name: 'foo', path: 'foo') }
  let!(:project) { projects.create!(namespace_id: namespace.id, project_namespace_id: namespace.id) }
  let!(:issue) { issues.create!(project_id: project.id, work_item_type_id: issue_type.id, namespace_id: namespace.id) }
  let!(:issuable_resource_link1_dup1) { issuable_resource_links.create!(issue_id: issue.id, link: "https://gitlab.com/link1") }
  let!(:issuable_resource_link1_dup2) { issuable_resource_links.create!(issue_id: issue.id, link: "https://gitlab.com/link1") }
  let!(:issuable_resource_link1) { issuable_resource_links.create!(issue_id: issue.id, link: "https://gitlab.com/link1") }
  let!(:issuable_resource_link2) { issuable_resource_links.create!(issue_id: issue.id, link: "https://gitlab.com/link2") }

  describe '#up' do
    it 'deletes duplicate issuable links' do
      expect { migrate! }.to change { issuable_resource_links.count }.by(-2)
      expect { issuable_resource_link1_dup1.reload.persisted? }.to raise_error(ActiveRecord::RecordNotFound)
      expect { issuable_resource_link1_dup2.reload.persisted? }.to raise_error(ActiveRecord::RecordNotFound)
      expect(issuable_resource_link1.reload.persisted?).to be_truthy
      expect(issuable_resource_link2.reload.persisted?).to be_truthy
    end
  end

  describe '#down' do
    it 'does nothing' do
      migrate!

      expect { schema_migrate_down! }.not_to change { issuable_resource_links.count }
    end
  end
end
