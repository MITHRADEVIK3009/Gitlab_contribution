# frozen_string_literal: true

module Packages
  module Conan
    class ProcessPackageFileWorker
      include ApplicationWorker

      data_consistency :sticky
      queue_namespace :package_repositories
      feature_category :package_registry
      deduplicate :until_executed
      idempotent!

      def perform(package_file_id)
        package_file = ::Packages::PackageFile.find_by_id(package_file_id)
        return unless package_file

        ::Packages::Conan::MetadataExtractionService.new(package_file).execute
      rescue StandardError => e
        Gitlab::ErrorTracking.track_exception(e)
      end
    end
  end
end
