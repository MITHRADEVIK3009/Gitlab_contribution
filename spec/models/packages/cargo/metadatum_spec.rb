# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Packages::Cargo::Metadatum, feature_category: :package_registry do
  describe 'relationships' do
    it { is_expected.to belong_to(:package) }
  end

  describe 'validations' do
    it { is_expected.to validate_presence_of(:package) }
  end

  describe 'index_json', :aggregate_failures do
    let(:valid_json) do
      { 'name' => 'foo', 'vers' => '0.1.0', 'deps' => [],
        'cksum' => 'd867001db0e2b6e0496f9fac96930e2d42233ecd3ca0413e0753d4c7695d289c', 'v' => 2 }
    end

    it { is_expected.to allow_value(valid_json).for(:index_content) }
  end

  describe 'index_content is invalid when extra field is present' do
    let(:invalid_json) do
      { 'name' => 'foo', 'vers' => '0.1.0', 'deps' => [],
        'cksum' => 'd867001db0e2b6e0496f9fac96930e2d42233ecd3ca0413e0753d4c7695d289c', 'v' => 2, 'bad' => 'bad' }
    end

    it { is_expected.not_to allow_value(invalid_json).for(:index_content) }
  end
end
