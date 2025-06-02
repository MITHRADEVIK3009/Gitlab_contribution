# frozen_string_literal: true

require 'spec_helper'
require_migration!

RSpec.describe UpdateRepositoryUpdatedAtAndWikiRepositoryUpdatedAt, :migration, feature_category: :database do
  let(:migration) { described_class.new }
  let(:projects) { table(:projects) }
  let(:namespaces) { table(:namespaces) }
  let(:organizations) { table(:organizations) }
  let(:organization) { organizations.create!(name: 'organization', path: 'organization') }

  let(:namespace1) { namespaces.create!(name: 'namespace 1', path: 'namespace1', organization_id: organization.id) }
  let(:namespace2) { namespaces.create!(name: 'namespace 2', path: 'namespace2', organization_id: organization.id) }
  let(:namespace3) { namespaces.create!(name: 'namespace 3', path: 'namespace3', organization_id: organization.id) }

  before do
    timestamp = Time.utc(2025, 1, 1, 12, 0, 0)

    projects.create!(
      namespace_id: namespace1.id,
      project_namespace_id: namespace1.id,
      organization_id: organization.id,
      last_repository_updated_at: timestamp
    )

    projects.create!(
      namespace_id: namespace2.id,
      project_namespace_id: namespace2.id,
      organization_id: organization.id,
      last_repository_updated_at: timestamp
    )

    projects.create!(
      namespace_id: namespace3.id,
      project_namespace_id: namespace3.id,
      organization_id: organization.id,
      last_repository_updated_at: timestamp
    )
  end

  describe '#up' do
    it 'copies last_repository_updated_at to repository_updated_at and wiki_repository_updated_at' do
      migrate!

      projects.all.find_each do |project|
        expect(project.repository_updated_at).to eq(project.last_repository_updated_at)
        expect(project.wiki_repository_updated_at).to eq(project.last_repository_updated_at)
      end
    end
  end
end
