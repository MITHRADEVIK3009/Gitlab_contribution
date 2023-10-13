# frozen_string_literal: true

require 'spec_helper'

RSpec.describe API::Entities::Ci::RunnerManager do
  let_it_be(:runner_manager) { create(:ci_runner_machine) }

  let(:entity) { described_class.new(runner_manager) }

  subject { entity.as_json }

  exposed_fields = %i[id executor_type ip_address version platform architecture system_xid]

  exposed_fields.each do |field|
    it "exposes runner manager #{field}" do
      expect(subject[field]).to eq(runner_manager.public_send(field))
    end
  end
end
