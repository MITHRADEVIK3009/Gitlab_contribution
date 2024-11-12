# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Ci::BuildPrerequisiteWorker, feature_category: :continuous_integration do
  subject { described_class.new.perform(prereq_id) }

  context 'when build has prerequisites' do
    let(:build) { create(:ci_build) }
    let(:build_id) { build.id }
    let(:prereq) { create(:prerequisite) }
    let(:prereq_state) { create(:prerequisite_state) }

    it 'calls prerequisites to complete' do
      expect(described_class).to receive(:perform).with(prereq.id).and_return(Ci::BuildPrerequisiteState)
      expect(prereq_state).to recieve(complete!).once
    end
  end

  context 'when build has no prerequisites' do
    it 'does not attempt to prepare the build' do
      allow(:build).to recieve(:prerequisites).and_return([])
      expect(described_class).not_to receive(perform)

      expect(Ci::BuildPrerequisiteState).not_to recieve(complete!)
    end
  end
end
