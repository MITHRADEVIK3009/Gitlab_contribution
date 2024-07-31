# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Packages::Conan::MetadataExtractionService, feature_category: :package_registry do
  describe '#execute' do
    let(:package) { create(:conan_package) }
    let(:package_file) { create(:conan_package_file) }
    let(:service) { described_class.new(package_file) }
    let(:file_path) { Rails.root.join("spec/fixtures/packages/conan/package_files/conaninfo.txt") }
    let(:bad_file_path) { Rails.root.join("spec/fixtures/packages/conan/package_files/corrupted_conaninfo.txt") }

    before do
      file_double = Struct.new(:file_path).new(file_path)
      allow(package_file.file).to receive(:use_open_file).and_yield(file_double)
    end

    it 'extracts and writes metadata' do
      expect(Packages::Conan::Metadatum).to receive(:find_or_create_by!)
                                              .with(package: package_file.package)
                                              .and_call_original

      service.execute

      metadatum = Packages::Conan::Metadatum.find_by!(package: package_file.package)
      expect(metadatum.os).to eq('Macos')
      expect(metadatum.architecture).to eq('x86_64')
      expect(metadatum.build_type).to eq('Release')
      expect(metadatum.compiler).to eq('apple-clang')
      expect(metadatum.compiler_libcxx).to eq('libc++')
      expect(metadatum.compiler_version).to eq('10.0')
    end

    context 'when an error occurs' do
      before do
        allow(Packages::Conan::Metadatum).to receive(:find_or_create_by!).and_raise(StandardError)
      end

      it 'tracks the exception and returns nil' do
        expect(Gitlab::ErrorTracking).to receive(:track_exception)
        expect(service.execute).to be_nil
      end
    end

    context 'with a bad conaninfo.txt file' do
      before do
        bad_file = Struct.new(:file_path).new(bad_file_path)
        allow(package_file.file).to receive(:use_open_file).and_yield(bad_file)
      end

      it 'does not raise an exception and handles malformed files gracefully' do
        expect { service.execute }.not_to raise_error
        metadatum = Packages::Conan::Metadatum.find_by(package: package_file.package)
        %w[os architecture build_type compiler compiler_libcxx compiler_version].each do |attribute|
          expect(metadatum.send(attribute)).to eq(nil)
        end
      end
    end
  end
end
