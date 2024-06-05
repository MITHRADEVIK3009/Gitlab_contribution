# frozen_string_literal: true

require 'spec_helper'
require_migration!

RSpec.describe RemovePagesWithNullProject, feature_category: :pages do
  let(:migration) { described_class.new }
  let(:pages_domains) { table(:pages_domains) }

  let(:namespace1) { table(:namespaces).create!(name: 'namespace1', path: 'namespace1') }
  let(:namespace2) { table(:namespaces).create!(name: 'namespace2', path: 'namespace2') }
  let(:project1) { table(:projects).create!(namespace_id: namespace1.id, project_namespace_id: namespace1.id) }
  let(:project2) { table(:projects).create!(namespace_id: namespace2.id, project_namespace_id: namespace2.id) }

  before do
    pages_domains.create!(project_id: project1.id, domain: 'example1.com', verification_code: 'code')
    pages_domains.create!(project_id: nil, domain: 'example2.com', verification_code: 'code')
    pages_domains.create!(project_id: project2.id, domain: 'example3.com', verification_code: 'code')
    pages_domains.create!(project_id: nil, domain: 'example4.com', verification_code: 'code')
  end

  describe "#up" do
    it 'removes pages_domains with null project_id' do
      expect { migrate! }.to change { pages_domains.where(project_id: nil).count }.from(2).to(0)
    end
  end

  describe "#down" do
    it 'does nothing on down' do
      expect { migration.down }.not_to change { pages_domains.count }
    end
  end
end
