# frozen_string_literal: true

require 'spec_helper'
require_migration!

RSpec.describe RemovePagesWithNullProject, feature_category: :pages do
  let(:migration) { described_class.new }
  let(:pages_domains) { table(:pages_domains) }

  before do
    pages_domains.create!(project_id: 1, domain: 'example1.com', verification_code: 'code')
    pages_domains.create!(project_id: nil, domain: 'example2.com', verification_code: 'code')
    pages_domains.create!(project_id: 2, domain: 'example3.com', verification_code: 'code')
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
