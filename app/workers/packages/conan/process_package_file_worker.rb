# frozen_string_literal: true

module Packages
  module Conan
    class ProcessPackageFileWorker
      include ApplicationWorker
      include ::Packages::ErrorHandling

      data_consistency :sticky
      queue_namespace :package_repositories
      feature_category :package_registry
      deduplicate :until_executed
      idempotent!

      def perform(package_file_id)
        package_file = ::Packages::PackageFile.find_by_id(package_file_id)

        ::Packages::Conan::MetadataExtractionService.new(package_file).execute
      end
    end
  end
end
