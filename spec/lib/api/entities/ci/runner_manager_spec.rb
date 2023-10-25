# frozen_string_literal: true

require 'spec_helper'

RSpec.describe API::Entities::Ci::RunnerManager, feature_category: :api do
  let_it_be(:ci_runner_machine) { create(:ci_runner_machine) }
  let(:entity) { described_class.new(ci_runner_machine) }

  subject { entity.as_json }

  exposed_fields = %i[id created_at contacted_at system_xid version revision platform architecture ip_address status
    config]

  exposed_fields.each do |field|
    it "exposes runner_manager #{field}" do
      expect(subject[field]).to eq(ci_runner_machine.public_send(field))
    end
  end

  it "exposes basic runner info" do
    expect(subject[:runner].keys).to include("description", "active", "name", "platform", "architecture",
      "run_untagged", "runner_type")
  end
end
