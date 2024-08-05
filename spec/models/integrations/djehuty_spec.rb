# frozen_string_literal: true

require 'securerandom'
require 'spec_helper'

RSpec.describe Integrations::Djehuty, feature_category: :integrations do
  let_it_be(:project) { create(:project) }

  let(:active) { true }
  let(:url) { '' }
  let(:api_key) { SecureRandom.hex(32) }

  let(:instance) do
    described_class.new(
      active: active,
      project: project,
      url: url,
      api_key: api_key
    )
  end

  let(:saved_instance) do
    instance.save!
    instance
  end

  describe 'validations' do
    subject { instance }

    context 'when djehuty is active' do
      let(:active) { true }

      it { is_expected.to validate_presence_of(:url) }
      it { is_expected.to validate_presence_of(:api_key) }
    end
  end
end
