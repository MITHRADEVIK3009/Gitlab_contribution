# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Packages::Conan::ProcessPackageFileWorker, type: :worker, feature_category: :package_registry do
  let(:worker) { described_class.new }
  let(:package_file_id) { 1 }
  let(:package_file) { instance_double('Packages::PackageFile') }
  let(:metadata_extraction_service) { instance_double('Packages::Conan::MetadataExtractionService') }

  before do
    allow(Packages::PackageFile).to receive(:find_by_id).with(package_file_id).and_return(package_file)
    allow(Packages::Conan::MetadataExtractionService).to receive(:new)
                                                           .with(package_file).and_return(metadata_extraction_service)
    allow(metadata_extraction_service).to receive(:execute)
  end

  describe "#perform" do
    it "finds the package file by id" do
      worker.perform(package_file_id)
      expect(Packages::PackageFile).to have_received(:find_by_id).with(package_file_id)
    end

    it "initializes MetadataExtractionService with the package file" do
      worker.perform(package_file_id)
      expect(Packages::Conan::MetadataExtractionService).to have_received(:new).with(package_file)
    end

    it "executes the metadata extraction service" do
      worker.perform(package_file_id)
      expect(metadata_extraction_service).to have_received(:execute)
    end
  end
end
