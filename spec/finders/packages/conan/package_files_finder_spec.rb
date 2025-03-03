# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Packages::Conan::PackageFilesFinder, feature_category: :package_registry do
  let_it_be(:package) { create(:conan_package, without_package_files: true) }
  let_it_be(:package_files) { create_list(:conan_package_file, 2, package: package).map(&:file_name) }

  let(:params) { {} }
  let(:finder) { described_class.new(package, params) }

  describe '#execute' do
    subject(:found_package_files) { finder.execute }

    it { is_expected.to be_a(Array).and match_array(package_files) }

    context 'when no files exist' do
      let_it_be(:package) { create(:conan_package, without_package_files: true) }

      it { is_expected.to be_empty }
    end
  end
end
