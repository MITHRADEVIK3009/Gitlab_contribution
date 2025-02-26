# frozen_string_literal: true

module Packages
  module Conan
    class PackageFilesFinder < ::Packages::Conan::PackageFileFinder
      def initialize(package, params)
        super(package, nil, params)
      end

      def execute
        ServiceResponse.success(payload: { files: package_files })
      end

      def execute!
        result = execute
        raise ActiveRecord::RecordNotFound unless result.exists?

        result
      end

      private

      def package_files
        filter_files(package.installable_package_files)
      end
    end
  end
end
