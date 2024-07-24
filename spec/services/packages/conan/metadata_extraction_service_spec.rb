# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Packages::Conan::MetadataExtractionService, feature_category: :package_registry do
  let(:package) { create(:conan_package, :without_loaded_metadatum, without_package_files: true) }
  let(:file_path) {  Rails.root.join('spec/fixtures/packages/conan/package_files/conaninfo.txt') }
  let(:file_content) do
    <<~CONTENT
      arch=x86_64
      build_type=Release
      compiler=gcc
      compiler.libcxx=libstdc++11
      compiler.version=9
      os=Linux
    CONTENT
  end

  subject(:service) { described_class.new(package, file_path) }

  before do
    allow(File).to receive(:foreach).with(file_path).and_return(file_content.lines)
  end

  describe '#execute' do
    it 'extracts metadata and updates the package metadatum' do
      expect { service.execute }.to change { Packages::Conan::Metadatum.count }.by(1)

      metadatum = Packages::Conan::Metadatum.last
      expect(metadatum.package).to eq(package)
      expect(metadatum.os).to eq('Linux')
      expect(metadatum.architecture).to eq('x86_64')
      expect(metadatum.compiler).to eq('gcc')
      expect(metadatum.compiler_version).to eq('9')
      expect(metadatum.compiler_libcxx).to eq('libstdc++11')
      expect(metadatum.build_type).to eq('Release')
    end

    it 'does not create duplicate metadatum' do
      existing_metadatum = create(:conan_metadatum, package: package)

      expect { service.execute }.not_to change { Packages::Conan::Metadatum.count }
      expect(package.reload.conan_metadatum).to eq(existing_metadatum)
    end
  end
end
