# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Packages::Cargo::Package, type: :model, feature_category: :package_registry do
  describe 'relationships' do
    it { is_expected.to have_one(:cargo_metadatum).inverse_of(:package) }
  end
end
