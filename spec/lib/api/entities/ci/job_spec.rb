# frozen_string_literal: true

require 'spec_helper'

RSpec.describe API::Entities::Ci::Job do
  let_it_be(:job) { create(:ci_build) }

  let(:entity) { described_class.new(job) }

  subject { entity.as_json }

  exposed_fields = %i[tag_list artifacts_expire_at]

  exposed_fields.each do |field|
    it "exposes job #{field}" do
      expect(subject[field]).to eq(job.public_send(field))
    end
  end
end
