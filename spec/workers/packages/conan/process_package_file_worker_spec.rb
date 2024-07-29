# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Packages::Conan::ProcessPackageFileWorker, type: :worker, feature_category: :package_registry do
  describe '#perform' do
    let(:package) { create(:conan_package) }
    let(:file) { fixture_file_upload('spec/fixtures/packages/conan/package_files/conaninfo.txt', content: 'content') }

    subject(:worker) { described_class.new.perform(package, file) }

    context 'with valid package and file' do
      it 'calls MetadataExtractionService.execute' do
        expect(::Packages::Conan::MetadataExtractionService).to receive(:new).with(package, file).and_call_original
        expect(worker).to be_truthy
      end
    end

    context 'with nil package' do
      let(:package) { nil }

      it 'does not call MetadataExtractionService and returns nil' do
        expect(::Packages::Conan::MetadataExtractionService).not_to receive(:new)
        expect(worker).to be_nil
      end
    end

    context 'with nil file' do
      let(:file) { nil }

      it 'does not call MetadataExtractionService and returns nil' do
        expect(::Packages::Conan::MetadataExtractionService).not_to receive(:new)
        expect(worker).to be_nil
      end
    end
  end
end
