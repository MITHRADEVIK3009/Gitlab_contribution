# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Packages::Conan::MetadataExtractionService, feature_category: :package_registry do
  describe '#execute' do
    let(:package) { create(:conan_package) }
    let(:file_path) { Rails.root.join("spec/fixtures/packages/conan/package_files/conaninfo.txt") }
    let(:file) { File.open(file_path) if File.exist?(file_path) }
    let(:service) { described_class.new(package, file) }

    before do
      allow(File).to receive(:foreach).with(file).and_return(File.readlines(file_path))
    end

    it 'extracts and writes metadata' do
      expect(Packages::Conan::Metadatum).to receive(:find_or_create_by!).with(package: package).and_call_original

      service.execute

      metadatum = Packages::Conan::Metadatum.find_by!(package: package)
      expect(metadatum.os).to eq('Macos')
      expect(metadatum.architecture).to eq('x86_64')
      expect(metadatum.build_type).to eq('Release')
      expect(metadatum.compiler).to eq('apple-clang')
      expect(metadatum.compiler_libcxx).to eq('libc++')
      expect(metadatum.compiler_version).to eq('10.0')
    end
  end
end
