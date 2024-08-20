# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::Ci::Build::Prerequisite::AdmissionValidation, feature_category: :continuous_delivery do
  describe '#unmet?' do
    let(:build) { create(:ci_build) }

    subject { described_class.new(build).unmet? }

    context "when validation fails" do
      let(:unmet) { true }

      it { is_expected.to eq false }
    end
  end
end
