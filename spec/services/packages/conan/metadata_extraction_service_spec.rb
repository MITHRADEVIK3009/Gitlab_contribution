# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Packages::Conan::MetadataExtractionService, feature_category: :package_registry do
  describe '#execute' do
    let_it_be(:package_file) { create(:conan_package_file, :conan_package_info) }
    let(:service) { described_class.new(package_file) }

    it 'extracts and writes metadata' do
      metadatum = package_file.package.conan_metadatum

      expect { service.execute }.to change { metadatum.reset.os }.from(nil).to('Macos')
        .and change { metadatum.architecture }.from(nil).to('x86_64')
        .and change { metadatum.build_type }.from(nil).to('Release')
        .and change { metadatum.compiler }.from(nil).to('apple-clang')
        .and change { metadatum.compiler_libcxx }.from(nil).to('libc++')
        .and change { metadatum.compiler_version }.from(nil).to('10.0')
    end

    context 'when an error occurs' do
      let(:package) { package_file.package }
      let(:metadatum) { package.conan_metadatum }

      before do
        allow(package_file).to receive(:package).and_return(package)
        allow(package).to receive(:conan_metadatum).and_return(metadatum)
        allow(metadatum).to receive(:save!).and_raise(ActiveRecord::RecordInvalid.new(metadatum))
      end

      it 'tracks the exception and returns nil' do
        expect(Gitlab::ErrorTracking).to receive(:track_exception)
        expect(service.execute).to be_nil
      end
    end

    context 'with a bad conaninfo.txt file' do
      let_it_be(:package_file) { create(:conan_package_file, :corrupt_conan_package_info) }

      it 'ignores the corrupt conaninfo.txt file' do
        expect { service.execute }.not_to raise_error
        metadatum = package_file.package.conan_metadatum.reset
        %w[os architecture build_type compiler compiler_libcxx compiler_version].each do |attribute|
          expect(metadatum.send(attribute)).to be_nil
        end
      end
    end
  end
end
