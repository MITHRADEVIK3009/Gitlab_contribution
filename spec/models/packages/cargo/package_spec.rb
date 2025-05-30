# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Packages::Cargo::Package, type: :model, feature_category: :package_registry do
  describe 'relationships' do
    it { is_expected.to have_one(:cargo_metadatum).inverse_of(:package) }
  end

  describe 'validations' do
    describe '#name' do
      subject { build_stubbed(:cargo_package) }

      it 'allows accepted values' do
        is_expected.to allow_values('cargo-package', 'cargo-package123', 'cargo-package_123',
          'cargo-package-123').for(:name)
      end

      it 'does not allow special characters' do
        is_expected.not_to allow_values('cargo-package!', 'cargo-package@', 'cargo-package#',
          'cargo-package%').for(:name)
      end

      it 'does not allow names to start with non-alphabetic character' do
        is_expected.not_to allow_values('1cargo-package', '_cargo-package').for(:name)
      end

      it 'does not allow names with more than 64 characters' do
        is_expected.not_to allow_value('a' * 65).for(:name)
      end

      it 'does not allow reserved names' do
        is_expected.not_to allow_values('nul', 'con', 'prn', 'aux', 'com1', 'com2', 'com3', 'com4').for(:name)
      end
    end

    describe '.with_normalized_cargo_name' do
      let_it_be(:cargo_package) { create(:cargo_package, name: 'Foo-bAr_BAZ_buz') }

      subject { described_class.with_normalized_cargo_name('foo-bar-baz-buz') }

      it { is_expected.to match_array([cargo_package]) }
    end

    describe '#version' do
      it_behaves_like 'validating version to be SemVer compliant for', :cargo_package
    end
  end

  describe '#normalize_cargo_name' do
    let_it_be(:cargo_package) { create(:cargo_package) }

    subject { cargo_package.normalized_cargo_name }

    where(:package_name, :normalized_name) do
      [
        ['ASDF',           'asdf'],
        ['a-B_c-d',        'a-b-c-d'],
        ['a-------b-c__d', 'a-------b-c--d']
      ]
    end

    with_them do
      before do
        cargo_package.update_column(:name, package_name)
      end

      it { is_expected.to eq(normalized_name) }
    end
  end
end
