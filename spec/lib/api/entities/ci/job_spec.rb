# frozen_string_literal: true

require 'spec_helper'

RSpec.describe API::Entities::Ci::Job, feature_category: :api do
  let_it_be(:user) { create(:user) }
  let_it_be(:pipeline) { create(:ci_empty_pipeline, user: user) }
  let_it_be(:job) { create(:ci_build, name: "rspec", coverage: 30.212, pipeline: pipeline) }

  let(:entity) { described_class.new(job) }

  subject { entity.as_json }

  exposed_fields = %i[id status stage name ref tag coverage allow_failure created_at started_at finished_at erased_at
    user artifacts? duration runner runner_manager artifacts_expire_at tag_list]

  exposed_fields.each do |field|
    it "exposes job #{field}" do
      expect(subject[field]).to eq(job.public_send(field))
    end
  end

  it "exposes job queued_duration" do
    expect(subject[:queued_duration]).to be_an_instance_of(Float)
    expect(subject[:queued_duration]).to be > 0
  end

  it "exposes job pipeline" do
    expect(subject[:pipeline].keys).to include(:id, :iid, :project_id, :sha, :ref, :status, :source, :created_at,
      :updated_at, :web_url)
  end
end
