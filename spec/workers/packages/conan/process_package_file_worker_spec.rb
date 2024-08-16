# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Packages::Conan::ProcessPackageFileWorker, type: :worker, feature_category: :package_registry do
  let_it_be(:package_file) { create(:conan_package_file, :conan_package_info) }

  let(:worker) { described_class.new }

  describe "#perform" do
    it_behaves_like 'an idempotent worker' do
      let(:job_args) { [package_file.id] }
    end

    context 'with existing package file' do
      it 'calls the MetadataExtractionService' do
        expect_next_instance_of(::Packages::Conan::MetadataExtractionService, package_file) do |service|
          expect(service).to receive(:execute)
        end

        worker.perform(package_file.id)
      end
    end

    context 'with a non-existing package file' do
      it 'does not call the service' do
        expect(::Packages::Conan::MetadataExtractionService).not_to receive(:new)

        worker.perform(non_existing_record_id)
      end
    end

    context 'with an exception' do
      let(:exception) { StandardError.new('error') }

      before do
        allow_next_instance_of(::Packages::Conan::MetadataExtractionService, package_file) do |service|
          allow(service).to receive(:execute).and_raise(exception)
        end
      end

      it 'logs the exception' do
        expect(Gitlab::ErrorTracking).to receive(:track_exception).with(exception)

        worker.perform(package_file.id)
      end
    end
  end
end
