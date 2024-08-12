# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Packages::Conan::ProcessPackageFileWorker, type: :worker, feature_category: :package_registry do
  let(:worker) { described_class.new }
  let_it_be(:package_file) { create(:conan_package_file, :conan_package_info) }
  let(:package_file_id) { package_file.id }
  let(:metadata_extraction_service) { instance_double('Packages::Conan::MetadataExtractionService') }

  before do
    allow(Packages::PackageFile).to receive(:find_by_id).with(package_file_id).and_return(package_file)
    allow(Packages::Conan::MetadataExtractionService).to receive(:new)
                                                           .with(package_file).and_return(metadata_extraction_service)
    allow(metadata_extraction_service).to receive(:execute)
  end

  describe "#perform" do
    before do
      worker.perform(package_file_id)
    end

    it_behaves_like 'an idempotent worker' do
      let(:job_args) { [package_file_id] }
    end

    it "finds the package file by id" do
      expect(Packages::PackageFile).to have_received(:find_by_id).with(package_file_id)
    end

    it "initializes MetadataExtractionService with the package file" do
      expect(Packages::Conan::MetadataExtractionService).to have_received(:new).with(package_file)
    end

    it "executes the metadata extraction service" do
      expect(metadata_extraction_service).to have_received(:execute)
    end
  end

  describe "error handling" do
    it "catches and tracks exceptions" do
      allow(metadata_extraction_service).to receive(:execute).and_raise(StandardError.new("Test error"))

      expect(Gitlab::ErrorTracking).to receive(:track_exception).with(instance_of(StandardError))

      worker.perform(package_file_id)
    end
  end
end
