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

      def perform(package, file)
        return unless package && file

        ::Packages::Conan::MetadataExtractionService.new(package, file).execute
      end
    end
  end
end
