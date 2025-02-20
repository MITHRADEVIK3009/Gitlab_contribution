# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Packages::Conan::PackageFilesFinder, feature_category: :package_registry do
  let_it_be(:package) { create(:conan_package, without_package_files: true) }
  let_it_be(:package_file1) { create(:conan_package_file, package: package) }
  let_it_be(:package_file2) { create(:conan_package_file, package: package) }

  let(:params) { {} }
  let(:finder) { described_class.new(package, params) }

  describe '#execute' do
    subject(:package_files) { finder.execute }

    it { is_expected.to be_a(ActiveRecord::Relation) }
    it { is_expected.to contain_exactly(package_file1, package_file2) }

    context 'when no files exist' do
      let_it_be(:package) { create(:conan_package, without_package_files: true) }

      it { is_expected.to be_empty }
    end
  end

  describe '#execute!' do
    subject(:package_files) { finder.execute! }

    it { is_expected.to contain_exactly(package_file1, package_file2) }

    context 'when no files exist' do
      let_it_be(:package) { create(:conan_package, without_package_files: true) }

      it 'raises ActiveRecord::RecordNotFound' do
        expect { package_files }.to raise_error(ActiveRecord::RecordNotFound)
      end
    end
  end
end
